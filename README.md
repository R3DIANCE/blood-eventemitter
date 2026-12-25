# blood-eventemitter

Events for [Blood](https://blood-lang.org/): an event emitter, a typed event bus and
publish/subscribe with wildcard topics, and the parts that go with them, such as queues, debounce,
replay and derived state.

```sh
blood pkg add github:R3DIANCE/blood-eventemitter@v0.1.0 --path eventemitter --name eventemitter
```

```blood
let app = App {}
let greeter = app.on_login.on(greet)
app.on_login.once { mut app, event => app.log.push("${event.name} is the first") }

let walk = app.on_login.walk()
while app.on_login.next(mut walk) is .Some(call) { call(mut app, event) }

app.on_login.off(greeter)
```

| | |
|---|---|
| [eventemitter/README.md](eventemitter/README.md) | the guide, with a complete first program |
| [BENCHMARKS.md](BENCHMARKS.md) | how fast it is, how that was measured, and where a loop by hand is faster |

The package needs no permissions and has no dependencies. `blood test` runs everything.

## Licence

MIT
