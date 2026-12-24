import ConnectionLab
import Foundation

var link = Link()
var history: [Link.Attempt] = []
var naive = "idle"
let input = CommandLine.arguments.dropFirst()
let events = input.isEmpty ? ["+A", "-", "+B", "ok2", "ok1"] : Array(input)
for token in events {
  var effects: [Link.Effect] = []
  if token == "-" {
    naive = "idle"
    effects = link.disconnect()
  } else if token.hasPrefix("+"), token.count > 1 {
    let device = String(token.dropFirst())
    naive = "pending \(device)"
    effects = link.connect(device)
    if case .pending(let ticket) = link.state { history.append(ticket) }
  } else if token.hasPrefix("ok") || token.hasPrefix("end"),
    let id = Int(token.dropFirst(token.hasPrefix("ok") ? 2 : 3)),
    let ticket = history.first(where: { $0.id == id })
  {
    if token.hasPrefix("ok") {
      naive = "online \(ticket.device)"
      effects = link.opened(ticket)
    } else {
      naive = "idle"
      link.ended(ticket)
    }
  } else {
    print("Expected +device, -, okN or endN for an existing attempt, got \(token)")
    exit(2)
  }
  let guarded: String
  switch link.state {
  case .idle: guarded = "idle"
  case .pending(let a): guarded = "pending \(a.device)"
  case .online(let a): guarded = "online \(a.device)"
  }
  let actions = effects.map { effect in
    switch effect {
    case .open(let a): "open #\(a.id)"
    case .close(let a): "close #\(a.id)"
    case .cancel(let a): "cancel #\(a.id)"
    }
  }
  print(
    "\(token)  |  naive: \(naive)  |  guarded: \(guarded)  |  \(actions.joined(separator: ", "))")
}
