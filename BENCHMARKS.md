# Benchmarks

In nanoseconds: the median of 7 rounds, and in brackets the lowest and the highest round. One round
is the median of 15 samples of `blood bench`. The rounds ran the groups in turns forwards and
backwards. No other measurement ran meanwhile, but it is a desktop PC in normal use, which probably
explains the high outliers.

Intel Core i7-14700KF, pinned to one thread of a fast core, Windows 11, Blood 0.0.23, `-O3`.
The code is in
[eventemitter_bench.blood](eventemitter/eventemitter_bench.blood). Run it with `blood bench`.

## Listeners

Two different functions take turns, and each adds or xors one number. So this measures the way to
the listener, not its work. "By hand" is a loop over a `Vec` of functions, which knows no order, no
unsubscribing during the event and no `once`.

| | this package | by hand |
|---|---|---|
| emit to nobody | 1.2 (1.2 to 1.4) | 0.2 (0.2 to 0.2) |
| emit to 1 | 2.4 (2.3 to 2.6) | 1.2 (1.1 to 1.3) |
| emit to 10 | 17.5 (16.2 to 25.5) | 11.4 (11.1 to 14.0) |
| emit to 1,000 | 1,523 (1,443 to 1,644) | 1,142 (1,097 to 1,531) |
| to 10, with the loop from the README | 18.0 (17.6 to 25.0) |  |
| to 10, listeners are an enum and a `match` | 13.8 (13.7 to 19.1) |  |
| subscribe and unsubscribe after 1,000 others | 23.0 (22.8 to 23.2) |  |
| replace a random one of 10 | 16.6 (16.4 to 17.3) | 14.8 (14.5 to 15.4) |
| replace a random one of 1,000 | 25.4 (25.3 to 271) | 1,277 (1,257 to 1,424) |
| replace a random one of 100,000 | 87.4 (86.5 to 144) |  |

A plain loop is faster at calling: this package takes a third longer for 1,000 listeners and twice
as long for one. With 10 listeners the plain `Vec` is also a little faster at replacing one.

## Topics

Half of the patterns are like `user.17.created` and half like `user.17.*`. Each event has one
listener, and events change between 64 topics. "By hand" compares the topic with every pattern.

| patterns | this package | by hand |
|---|---|---|
| 10 | 49.1 (48.6 to 50.5) | 32.3 (32.2 to 33.9) |
| 1,000 | 52.9 (52.5 to 54.3) | 2,781 (2,763 to 2,871) |
| 100,000 | 58.5 (57.9 to 60.1) |  |

Subscribing to a new pattern among 1,000 and unsubscribing takes 50.9 ns. For ten patterns,
trying them all is faster.

## The other parts

| | this package | by hand |
|---|---|---|
| `Queue`: 64 events in and out | 50.9 (50.2 to 93.1) |  |
| `Latest`: 64 events for 16 keys, then 16 out | 541 (529 to 569) |  |
| `Frame`: 1,000 events in, read once | 230 (228 to 242) | 221 (220 to 258) |
| `Debounce`: one `push` and one `poll` | 2.6 (2.4 to 2.8) |  |
| `Delay`: take what is due and add one, among 100 | 36.1 (35.7 to 38.9) |  |
| the same among 10,000 | 74.6 (74.3 to 77.4) |  |
| `Graph`: one change through a chain of 100 steps | 657 (651 to 686) |  |

By hand for `Frame` is one `Vec` that is filled, read and cleared.

## Memory

No benchmark allocates once warm: `blood bench` counts 0 allocations for each step, except for
replacing one of 100,000 listeners. There it is 1 in 60,000, while the storage still grows to its
final size. The README lists the bytes for each part, and tests check the numbers for listeners.

## eventemitter.shared

The code is in [shared_bench.blood](shared/shared_bench.blood). The event has a number and two
coordinates and takes 11 bytes. There is no network in these numbers. "To 1 client" means: send the
event, write a packet for the client, and take the packet with its confirmation. "By hand" packs the
event for each client into a buffer of its own and does nothing else: no numbers, no confirmations,
nothing kept to send again. Two of the 7 rounds were repeated because
another program was compiling during them.

| | this package | by hand |
|---|---|---|
| to 1 client | 47.7 (46.2 to 49.3) | 8.1 (7.8 to 8.6) |
| to 100 | 3,164 (3,142 to 3,503) | 836 (822 to 960) |
| to 10,000 | 332,588 (325,469 to 341,056) | 89,605 (87,964 to 95,097) |
| 100 events to a room of 100 among 10,000 clients | 278,569 (259,431 to 450,275) |  |
| 100 events from a client, handled and confirmed | 3,432 (3,356 to 3,472) |  |
| `tick` with 10,000 clients and nothing to do | 79,553 (77,413 to 83,777) |  |
| pack one event into a buffer that is used again | 3.9 (3.8 to 4.1) |  |
| the same with `blood_core.packed` | 8.6 (8.4 to 9.3) |  |
| read one | 2.7 (2.6 to 3.2) |  |

None of these allocates, except `blood_core.packed`, which makes a new buffer each time. That is why
events are packed with `bind.Pack` into buffers that stay, and `blood_core` does the rest: the
fingerprint of the contract, the passes of the clients, and reading the first packets strictly.

An event as small as this one is packed so fast that doing it once for all clients saves no time. It
saves memory: 4 bytes for each client instead of a copy.

## Why it is built this way

Measured on the same thread with trial versions that are not in the repository, one run each.

**Listeners lie in a row, sorted.** The other candidate was a linked list in slots, where
unsubscribing needs no search.

| | emit to 1,000 | replace in 10 | in 1,000 | in 100,000 | bytes for each function |
|---|---|---|---|---|---|
| sorted rows (chosen) | 1,500 ns | 17 ns | 26 ns | 94 ns | 24 |
| linked slots | 1,560 ns | 6.9 ns | 5.9 ns | 12 ns | 32 |
| sorted rows and a table of slots | 1,500 ns | 9.4 ns | 10 ns | 14 ns | 32 |

Events are far more frequent than subscriptions, so memory and emitting decided it. A row also
needs nothing to be released when you leave the loop early.

**What `std` has is used where it fits.** `Queue` keeps its events in `std.VecDeque`, which took
40 ns for 64 events where a ring of its own took 160 ns. `Delay` does not use `std.SlotMap`: its own
slots took 38 ns instead of 44 ns among 100 events, 75 ns instead of 83 ns among 10,000, and 52
bytes instead of 56 for each event.
