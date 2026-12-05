require "redis"

module NetworkResiliency
  module Adapter
    module Redis
      extend self

      def patch(instance = nil)
        return if patched?(instance)

        ::RedisClient::Config::Common.prepend(ReconnectTracking)

        if instance
          unless instance.is_a?(::Redis)
            raise ArgumentError, "expected Redis instance, found: #{instance}"
          end

          client = instance._client

          unless client.is_a?(::Redis::Client)
            raise ArgumentError, "unsupported Redis client: #{client}"
          end

          client.singleton_class.prepend(Instrumentation)
        else
          ::Redis::Client.prepend(Instrumentation)
        end
      end

      def patched?(instance = nil)
        if instance
          client = instance.instance_variable_get(:@client)

          client && client.singleton_class.ancestors.include?(Instrumentation)
        else
          ::Redis::Client.ancestors.include?(Instrumentation)
        end
      end

      IDEMPOTENT_COMMANDS = [
        "exists",
        "expire",
        "get",
        "getex",
        "getrange",
        "mget",
        "mset",
        "ping",
        "scard",
        "sdiff",
        "sdiffstore",
        "set",
        "sismember",
        "smembers",
        "smismember",
      ].freeze

      # redis-client's reconnect retries during one command on one client
      Reconnects = Struct.new(:config, :count, :suppress)
      RECONNECTS = :network_resiliency_redis_reconnects

      # redis-client's only gate on its own reconnect retry
      module ReconnectTracking
        def retry_connecting?(...)
          reconnects = Thread.current[RECONNECTS]
          return super unless reconnects&.config.equal?(self)
          return false if reconnects.suppress

          super.tap { |retrying| reconnects.count += 1 if retrying }
        end
      end

      refine ::Redis::Client do
        private

        def with_resilience(action, destination, idempotent, &block)
          timeout_key = action == :connect ? :connect_timeout : :read_timeout
          original_timeout = public_send(timeout_key)

          timeouts = NetworkResiliency.timeouts_for(
            adapter: :redis,
            action: action,
            destination: destination,
            max: original_timeout,
            units: :seconds,
          )

          unless idempotent
            # only try once, with most lenient timeout
            timeouts = timeouts.last(1)
          end

          # with a single timeout, leave retries to redis and observe them
          owns_retries = timeouts.size > 1

          if owns_retries
            # try at least as many times as redis would have
            timeouts.fill(timeouts.last, timeouts.size...native_attempts)
            reconnects&.suppress = true if action == :request
          end

          attempts = 0
          ts = -NetworkResiliency.timestamp

          begin
            attempts += 1
            error = nil

            public_send("#{timeout_key}=", timeouts.shift)

            yield
          rescue ::Redis::BaseConnectionError, ::RedisClient::ConnectionError => e
            # Redis wraps RedisClient errors, which wrap socket errors
            error = (e.cause || e).class

            # the connect action already retried
            raise if e.is_a?(::Redis::CannotConnectError)

            retry if timeouts.size > 0

            # otherwise redis reruns the command, and with it this connect loop
            reconnects&.suppress = true if owns_retries

            raise
          ensure
            ts += NetworkResiliency.timestamp
            public_send("#{timeout_key}=", original_timeout)

            # redis's own retries happen within the request
            attempts += reconnects.count if action == :request && reconnects

            NetworkResiliency.record(
              adapter: :redis,
              action: action,
              destination: destination,
              duration: ts,
              error: error,
              timeout: original_timeout.to_f * 1_000,
              attempts: attempts,
            )
          end
        end

        def track_reconnects
          previous = Thread.current[RECONNECTS]
          Thread.current[RECONNECTS] = Reconnects.new(config, 0, false)
          yield
        ensure
          Thread.current[RECONNECTS] = previous
        end

        def reconnects
          scope = Thread.current[RECONNECTS]
          scope if scope&.config.equal?(config)
        end

        # Config exposes reconnect_attempts only through #retriable?
        def native_attempts
          retries = 0
          retries += 1 while config.retriable?(retries)
          retries + 1
        end

        def idempotent?(command)
          NetworkResiliency::Adapter::Redis::IDEMPOTENT_COMMANDS.include?(command)
        end
      end

      module Instrumentation
        using NetworkResiliency::Refinements
        using NetworkResiliency::Adapter::Redis

        # Redis routes single commands through #call_v; pipelines and blocking
        # calls bypass it
        def call_v(command)
          return super unless NetworkResiliency.enabled?(:redis)
          return super unless command.is_a?(Array)

          command_key = command.first.to_s.downcase

          # larger commands may have larger timeouts
          command_size = command.size.order_of_magnitude
          destination = [
            host,
            command_key,
            (command_size if command_size > 1),
          ].compact.join(":")

          idempotent = idempotent?(command_key)

          track_reconnects do
            with_resilience(:request, destination, idempotent) { super }
          end
        end

        private

        def connect
          return super unless NetworkResiliency.enabled?(:redis)

          with_resilience(:connect, host, true) { super }
        end
      end
    end
  end
end
