import ConnectionLab
import Testing

private func begin(_ link: inout Link, _ device: String = "A") throws -> Link.Attempt {
  let actions = link.connect(device)
  guard case .pending(let a) = link.state else { throw Failure.badState }
  #expect(actions.last == .open(a))
  return a
}
private enum Failure: Error { case badState }

@Test func disconnectWins() throws {
  var link = Link()
  let a = try begin(&link)
  #expect(link.disconnect() == [.cancel(a)])
  #expect(link.opened(a) == [.close(a)])
  #expect(link.state == .idle)
}

@Test func everyCompletionOrderKeepsLatestConnection() throws {
  for order in [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]] {
    var link = Link()
    let tickets = try ["A", "B", "A"].map { try begin(&link, $0) }
    for i in order {
      let effects = link.opened(tickets[i])
      #expect(effects == (i == 2 ? [] : [.close(tickets[i])]))
    }
    #expect(link.state == .online(tickets[2]))
  }
}

@Test func oldFailureCannotDropNewConnection() throws {
  var link = Link()
  let old = try begin(&link)
  let new = try begin(&link)
  _ = link.opened(new)
  link.ended(old)
  #expect(link.state == .online(new))
  link.ended(new)
  #expect(link.state == .idle)
}

@Test func duplicateSuccessAndDisconnectAreSafe() throws {
  var link = Link()
  let a = try begin(&link)
  _ = link.opened(a)
  #expect(link.opened(a).isEmpty)
  #expect(link.disconnect() == [.close(a)])
  #expect(link.disconnect().isEmpty)
}

@Test func closeComesBeforeOpeningAnotherDevice() throws {
  var link = Link()
  let a = try begin(&link)
  _ = link.opened(a)
  #expect(link.connect("B").first == .close(a))
}
