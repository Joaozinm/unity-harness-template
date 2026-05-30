---
paths:
  - "**/*.cs"
---

# C# / Unity Rules

## Namespaces and Usings
- Explicit `using` statements at file top — no global usings
- Namespace matches folder structure: `Company.Game.Module`
- One class per file (rare exceptions for tightly coupled small classes)

## Types and Nullability
- Prefer `int`, `float`, `bool` over boxed types in hot paths
- Use `?` nullable annotations when targeting Unity 2021.2+ with NRT enabled
- `string.IsNullOrEmpty()` or `string.IsNullOrWhiteSpace()` — never `== null` on strings
- Use `TryGetComponent<T>` instead of `GetComponent<T>` + null check

## Collections and Performance
- Avoid LINQ in `Update`, `FixedUpdate`, `LateUpdate` — GC allocations
- Pre-allocate collections with capacity where size is known
- Prefer `List<T>` over arrays for variable-length collections
- `Dictionary<K,V>` for O(1) lookups — never iterate list to find by ID
- Cache component references in `Awake`/`Start`, never call `GetComponent` per frame

## Unity Lifecycle
- `Awake` — initialize internal state, cache references
- `Start` — cross-object initialization after all Awake calls
- `OnEnable`/`OnDisable` — subscribe/unsubscribe events (prevents leaks)
- Never subscribe to events in `Start` if the object can be toggled — use `OnEnable`

## Events and Callbacks
- Use `event Action` / `event Action<T>` for decoupled communication
- Always unsubscribe in `OnDisable` or `OnDestroy`
- Avoid `SendMessage` — use direct references or events

## Async Patterns
- `async/await` is supported in Unity 2023+ but avoid in MonoBehaviours
- Prefer coroutines (`IEnumerator`) for frame-based timing
- `UniTask` (if installed) is acceptable for async patterns
- Never `await Task.Delay` in game code — causes frame-rate coupling issues

## Validation
```bash
dotnet format --verify-no-changes  # check formatting
dotnet build                        # verify compilation
```
