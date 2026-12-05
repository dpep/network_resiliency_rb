## Unreleased
- Requires Ruby 3.3 or newer.
- Redis adapter supports redis 5+ (built on redis-client) and drops redis 4. Upgrade the redis gem before upgrading this gem.
- Redis retries come from one layer per command. In observe mode, and for non-idempotent commands, redis retries per its `reconnect_attempts` and this gem records them. In resilient mode with dynamic timeouts, this gem retries instead, at least as many times as `reconnect_attempts` would.
- Redis request `attempts` include redis's own retries.
- Faraday adapter supports faraday 2.

###  v0.8.2  (2024-03-13)
- revert ddog sampling
- Revert "lower secondary timeout"

###  v0.8.1  (2024-03-12)
- lower secondary timeout

###  v0.8.0  (2024-03-12)
- secondary timeout
- cover http socket error

###  v0.7.15  (2024-03-08)
- higher def timeouts

###  v0.7.14  (2024-03-07)
- lower dynamic timeout
- timeout-min

###  v0.7.13  (2024-03-04)
- downsampling
- redis resiliency

###  v0.7.12  (2024-02-23)
- improve metric sampling
- lower resiliency threshold
- power buckets

###  v0.7.11  (2024-02-20)
- lower dynamic timeout
- fix metric specs
- extend cache ttl

###  v0.7.10  (2024-02-15)
- ddog sampling
- reconnect redis
- sync logging
- warn method

###  v0.7.9  (2024-02-07)
- sync frequency

###  v0.7.8  (2024-02-07)
- lazy syncing
- timeout metric

###  v0.7.7  (2024-01-23)
- syncer stats

###  v0.7.6  (2024-01-16)
- dynamic timeout logging fix

###  v0.7.5  (2023-12-14)
- syncing stats
- stats cache

###  v0.7.4  (2023-12-13)
- increase dynamic timeouts

###  v0.7.3  (2023-12-13)
- dynamic timeout distribution

###  v0.7.2  (2023-12-13)
- dynamic timeout stats
- deadline metric

###  v0.7.1  (2023-12-12)
- observe! and fix mode recursion

###  v0.7.0  (2023-12-11)
- proc support for mode
- rails adapater and deadline

###  v0.6.9  (2023-12-07)
- tag mode
- request timeout header

###  v0.6.8  (2023-12-04)
- slim metrics

###  v0.6.7  (2023-12-04)
- auto patch
- adapter stubbing

###  v0.6.6  (2023-11-29)
- path normalization
- http destination ordering

###  v0.6.5  (2023-11-28)
- per action modes

###  v0.6.4  (2023-11-27)
- request normalization context

###  v0.6.3  (2023-11-27)
- custom request normalization

###  v0.6.2  (2023-11-26)
- syncer
- redis without_reconnect

###  v0.6.1  (2023-11-21)
- bugfix
- redis system errors

###  v0.6.0  (2023-11-21)
- http resiliency
- redis resilience
- spec cleanup

###  v0.5.1  (2023-11-17)
- support nil timeouts

###  v0.5.0  (2023-11-16)
- postgres timeout stats
- mysql timeout stats
- http resiliency

###  v0.4.1  (2023-11-14)
- timeout units

###  v0.4.0  (2023-11-13)
- redis resiliency
- timeouts_for
- mode

###  v0.3.2  (2023-11-03)
- stats observability
- surface errors in specs
- destination filter
- error observability
- improve order of magnitude

###  v0.3.1  (2023-11-02)
- sync thread safety
- order of magnitude stats
- stats engine
- improve stats aggregation
- lua v1
- thread safety
- postgres adapter

###  v0.3.0  (2023-10-04)
- mysql adapter
- faraday version constraint

###  v0.2.1  (2023-10-02)
- prevent recursion
- test coverage

###  v0.2.0  (2023-10-01)
- high level patch
- redis adapter
- mock redis
- freeze time in specs

###  v0.1.1  (2023-09-27)
- prevent double patching
- filter ip addresses
- simplify
- configure

###  v0.1.0  (2023-09-26)
- rework faraday adapter
- faraday
- adapter scoped enabled
- scope rspec helper
- adapter tag
- enable disable block mode
- drop ruby 2.7 support
- resiliency
- pointer
- code coverage upgrade
- requirements
- http adapter
- mock http server
- add ddtrace to dev

###  v0.0.2  (2023-05-09)
- rename to Network Resiliency
- fix sample variance
- upgrade / fix stats
- github actions
- register middleware
- stats

###  v0.0.1  (2021-09-10)
- init

