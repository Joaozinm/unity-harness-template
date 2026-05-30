---
name: play-mode-patterns
description: Reference for Unity Play Mode testing patterns — coroutines, UI, events, physics, input, mobile
triggers:
  - "how to test coroutines"
  - "how to test UI in Unity"
  - "how to test physics"
  - "how to mock in Unity"
  - "how to test events"
  - "best practice for testing"
  - "pattern for testing"
  - "how to test input"
  - "how to test mobile"
tools:
  - WebSearch
  - Read
---

# Skill: Play Mode Patterns

## When to Use
When looking for established patterns for testing specific Unity systems.

## Process (AAPEV)

### Phase 1: Assess — Identify the Pattern Needed
Determine which category:
- Coroutine / async behavior
- Event system (C# events, UnityEvent, custom bus)
- Component dependencies / injection
- UI (uGUI, UI Toolkit)
- Physics / collision
- Input (old/new Input System)
- Mobile-specific (touch, orientation, performance)

### Phase 2: Analyze — Check Docs First
- Context7 Unity Test Framework docs FIRST
- Check Unity version — patterns differ between 2021/2022/2023/6000
- Check if `com.unity.test-framework` version matters for the pattern

### Phase 3 + 4: Plan + Execute — Deliver Pattern

---

## Pattern: Testing Coroutines
```csharp
[UnityTest]
public IEnumerator SpawnSystem_WhenStarted_SpawnsEnemyAfterDelay()
{
    var spawner = _root.AddComponent<EnemySpawner>();
    spawner.spawnDelay = 0.1f;

    spawner.StartSpawning();
    yield return new WaitForSeconds(0.2f); // wait past spawn delay

    Assert.That(spawner.ActiveEnemyCount, Is.EqualTo(1));
}
```

## Pattern: Testing C# Events
```csharp
[Test]
public void HealthSystem_WhenDamageTaken_FiresOnDamageEvent()
{
    var wasFired = false;
    _health.OnDamage += () => wasFired = true;

    _health.TakeDamage(10);

    Assert.That(wasFired, Is.True);
}

[Test]
public void HealthSystem_WhenHealthZero_FiresOnDeathEvent()
{
    var deathData = default(DeathEventArgs);
    _health.OnDeath += args => deathData = args;

    _health.TakeDamage(999);

    Assert.That(deathData.KillerTag, Is.EqualTo("Enemy"));
}
```

## Pattern: Dependency Injection (No FindObjectOfType)
```csharp
// Production code — injectable
public class Enemy : MonoBehaviour
{
    [SerializeField] private HealthSystem _health;
    public void Initialize(HealthSystem health) => _health = health;
}

// Test — inject directly
[SetUp]
public void SetUp()
{
    _root = new GameObject();
    _enemy = _root.AddComponent<Enemy>();
    _health = _root.AddComponent<HealthSystem>();
    _enemy.Initialize(_health); // inject, don't Find
}
```

## Pattern: Testing UI Buttons (uGUI)
```csharp
[UnityTest]
public IEnumerator StartButton_WhenClicked_LoadsGameScene()
{
    var button = _canvas.GetComponentInChildren<Button>();
    button.onClick.Invoke(); // invoke directly, no pointer simulation needed
    yield return null;

    // Assert scene or state change
}
```

## Pattern: Testing Physics / Collisions
```csharp
[UnityTest]
public IEnumerator Projectile_WhenHitsWall_DestroysItself()
{
    var projectile = CreateProjectile();
    var wall = CreateWall(position: Vector3.forward * 1f);

    // Move projectile toward wall
    projectile.Launch(Vector3.forward * 10f);

    // Wait for physics to process
    yield return new WaitForFixedUpdate();
    yield return new WaitForFixedUpdate();

    Assert.That(projectile == null, Is.True); // destroyed
}
```

## Pattern: Testing New Input System (Mobile Touch)
```csharp
// Use InputTestFixture from com.unity.inputsystem
using UnityEngine.InputSystem;

public class TouchTests : InputTestFixture
{
    [UnityTest]
    public IEnumerator SwipeGesture_WhenDetected_TriggersAction()
    {
        var touchscreen = InputSystem.AddDevice<Touchscreen>();
        
        BeginTouch(0, new Vector2(100, 100));
        yield return null;
        MoveTouch(0, new Vector2(200, 100));
        yield return null;
        EndTouch(0, new Vector2(200, 100));
        yield return null;

        Assert.That(_gestureDetector.LastGesture, Is.EqualTo(GestureType.SwipeRight));
    }
}
```

## Pattern: Testing ScriptableObjects (Edit Mode)
```csharp
[Test]
public void ItemData_WhenPriceMultiplied_ReturnsCorrectValue()
{
    // ScriptableObjects can be created in tests without a scene
    var item = ScriptableObject.CreateInstance<ItemData>();
    item.basePrice = 100;

    float result = item.GetPriceWithTax(0.2f);

    Assert.That(result, Is.EqualTo(120f));
    Object.Destroy(item); // required for SO too
}
```

## Pattern: Testing Mobile Performance (Play Mode)
```csharp
[UnityTest]
public IEnumerator SpawnPool_WhenPoolFull_ProducesZeroGCAlloc()
{
    _pool.Prewarm(50);

    // Force GC before measurement
    System.GC.Collect();
    long before = System.GC.GetTotalMemory(false);

    for (int i = 0; i < 50; i++)
    {
        var obj = _pool.Get();
        _pool.Return(obj);
    }

    yield return null;

    long after = System.GC.GetTotalMemory(false);
    Assert.That(after - before, Is.LessThan(1024), "Pool should not allocate");
}
```

### Phase 5: Validate
- Confirm pattern matches Unity version in project
- Flag if `InputTestFixture` requires `com.unity.inputsystem` package
- Declare confidence level on any version-specific behavior
