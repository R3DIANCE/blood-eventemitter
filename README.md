# blood-eventemitter

Events for [Blood](https://blood-lang.org/), in three packages:

| | |
|---|---|
| [eventemitter](eventemitter/README.md) | an event emitter, a typed event bus and publish/subscribe with wildcard topics, with queues, debounce, replay and derived state. No permissions, no dependencies |
| [eventemitter.shared](shared/README.md) | events that a client and a server share, over any connection: one contract for both, rooms and broadcasts, requests, and nothing lost or repeated after a reconnect |
| [eventemitter.net](net/README.md) | carries the second over TCP with [blood-net](https://github.com/R3DIANCE/blood-net), and connects again by itself |

```sh
blood pkg add github:R3DIANCE/blood-eventemitter@v0.3.0 --path eventemitter --name eventemitter
blood pkg add github:R3DIANCE/blood-eventemitter@v0.3.0 --path shared --name eventemitter.shared
blood pkg add github:R3DIANCE/blood-net@v0.1.1 --path net --caps Clock,Net,Random
blood pkg add github:R3DIANCE/blood-eventemitter@v0.3.0 --path net --name eventemitter.net --caps Clock,Net,Random
```

Inside one program:

```blood
let app = App {}
let greeter = app.on_login.on(greet)
app.on_login.once { mut app, event => app.log.push("${event.name} is the first") }

let walk = app.on_login.walk()
while app.on_login.next(mut walk) is .Some(call) { call(mut app, event) }

app.on_login.off(greeter)
```

Between two:

```blood
client.send(.Say { text: "Hello" })                       // on the client

server.send(.Room(LOBBY), .Said { who: "Ada", text })     // on the server
```

Each guide starts with a complete program. [chat](examples/chat) is a server and a client
over TCP with sockets of their own.
[BENCHMARKS.md](BENCHMARKS.md) says how fast it all is, how that was measured, and where a loop by
hand is faster.

`blood test` runs the tests, and `sh tools/chat.sh PROGRAM` runs the chat as three programs whose
connections break.

## Licence

MIT
