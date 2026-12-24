/// The driver owns the transport. Every attempt must use its own handle.
/// Serialize calls on one actor; commit a transition before running its effects.
public struct Link: Sendable {
  public struct Attempt: Hashable, Sendable {
    public let id: Int
    public let device: String
  }
  public enum State: Equatable, Sendable {
    case idle
    case pending(Attempt)
    case online(Attempt)
  }
  public enum Effect: Equatable, Sendable {
    case open(Attempt)
    case cancel(Attempt)
    case close(Attempt)
  }

  public private(set) var state: State = .idle
  private var serial = 0

  public init() {}

  public mutating func connect(_ device: String) -> [Effect] {
    let cleanup = disconnect()
    serial += 1
    let attempt = Attempt(id: serial, device: device)
    state = .pending(attempt)
    return cleanup + [.open(attempt)]
  }

  public mutating func disconnect() -> [Effect] {
    defer { state = .idle }
    switch state {
    case .idle: return []
    case .pending(let attempt): return [.cancel(attempt)]
    case .online(let attempt): return [.close(attempt)]
    }
  }

  public mutating func opened(_ attempt: Attempt) -> [Effect] {
    if state == .online(attempt) { return [] }
    guard state == .pending(attempt) else { return [.close(attempt)] }
    state = .online(attempt)
    return []
  }

  public mutating func ended(_ attempt: Attempt) {
    if state == .pending(attempt) || state == .online(attempt) { state = .idle }
  }
}
