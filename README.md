# Behavior Tree Technique Document

A behavior tree is a description language, used to illustrate the behavior of an entity. It is a tree structure, with root nodes, allowing each nodes has arbitary number of child nodes. Leaves nodes must be specific action nodes, and branch nodes are often logic nodes.

## 1. Behavior Tree General Syntax

Logic nodes:

- selector: execute root nodes in order, return on first success node. If no node success, return failure. 

In order word, this node expect the childs to "fail"

- sequence: execute root nodes in order, return on first failure node. If no node failure, return success.

In order word, this node expect the childs to "success"

Action nodes:

- general nodes: can do anything, return success, failure or running

Above elements are basics of behavior tree. 

In most of the case (Unity, Godot, Unreal, etc), behavior tree is updated base on `ticks`. Ticks are time slices when the game/entity logic is updated. Inside a updating ticks, the system will enumerate the whole behavior tree, checking the nodes condition, and execute corresponding actions.

If a node is `running`, it will be executed again in the next tick. If a node is `success` or `failure`, execution flow will go to next node.

***
### Examples: 

This is a example of an entity patroling.

```
patrol (sequence)
├── EnterIdle (node: action)
├── PlayAnimation "Idle"(node: action)
├── Parallel
│   ├── PlayerInsightPal(node: action)
│   ├── Wait 2.0 to 4.0 sec(node: action)
│   └── HostileChoosepos(node: action)
├── PlayAnimation "Walk"(node: action)
└── Parallel
    └── MoveToPos(node: action)
```

In this example, the patrol behavior is a sequence. It will execute `EnterIdle` and `PlayAnimation "Idle"` first, then it will execute the parallel nodes. 

Since these two nodes are just actions, so they always return `success`. Remember that sequence will continue execution, and quit once it encounter a failure nodes. 

When execute into parallel, the system will execute both nodes at the same time. (Parallel is not part of common btree syntax. It's engine specific implementation!) when `PlayerInsightPal` return `failure`, it means entity encounter a hostile. so Parallel will return `failure`, and sequence will quit with `failure`.

If in parallel there's no hostile, then execution just continue. Here we assume following nodes all return success, then partol sequence will return success.


For `running` states, let's focus when inside `MoveToPos`. the entity will not phase onto the destination at once, so when on route to destination, `MoveToPos` will return `running`. 

When a node give `running` state, the update of btree will hold here , saving the execution stacks, and wait untill next ticks incoming.

So in this example, when `MoveToPos` return `running`, the execution will hold here, and wait for next ticks.

Here is the point: If inside a behaviour tree, you need to perform some actions that takes time, you need to return `running` state. And the system will wait for next ticks. For example: aimming an entity, move to a position, searching for something, etc.

When it reach the destination, it will return `success`. So the sequence will continue to execute next nodes. But here we have no more nodes, so the sequence will return `success` as well.

Noticed that all nodes here need your own implementation. They are neither part of behavior tree syntax, nor part of engine implementation. You need to read your engine manual, and write codes to implement these nodes.

## 2. Behavior Tree Requirements


用行为树实现以下逻辑（可以根据你开发喜好调整细节）：
默认行为：巡逻（随机移动）
当玩家在视野内时：去往玩家坐标，规划行为路径
当玩家距离 <=1 且攻击就绪时：攻击玩家
攻击后或追击超时（5秒）：返回巡逻


## 3. Behavior Tree Implementation
```
root_selector (selector)
├── combat_sequence (sequence)
│   ├── PlayerInsight (nodes)
│   ├── Repeat x1 (decorator)
│   │   └── combat_status (selector)
│   │       ├── attack (sequence)
│   │       │   ├── PlayerInrange (node)
│   │       │   ├── PlayAnimation "Air" (nodes)
│   │       │   └── attack_placeholder (nodes)
│   │       └── TimeLimit 5.0 sec (decorator)
│   │           └── chase (sequence)
│   │               ├── PlayAnimation "Run" (nodes)
│   │               └── ChasePlayer (nodes)
└── patrol (sequence)
    ├── EnterIdle
    ├── PlayAnimation "Idle"
    ├── Parallel
    │   ├── PlayerInsightPal
    │   ├── Wait 2.0 to 4.0 sec
    │   └── HostileChoosepos
    ├── PlayAnimation "Walk"
    └── Parallel
        └── MoveToPos
```


`root selector`: execute root nodes in order, return on first success node. If no node success, return failure.

since hostile will not always insight, so in most of the time we are expect `combat_sequence` to fail. It will fail on first node `PlayerInsight`. So `root selector` will continue to execute `patrol` nodes.

The `patrol` nodes are demostrated in previous section. 
When `patrol` sequence executing `Parallel`, if player is spotted, `PlayerInsightPal` will return `failure`(Yes I invert the result on implementation, but it's not matter). So `Parallel` will return `failure`, and `patrol` will return `failure`. So `root selector` encounter `patrol` fails, and going to next executions on next updating ticks. `root` will execute `combat_sequence` nodes.

Since our entity already spotted a hostile insight, so `PlayerInsight` will return `success`. And `Repeat` will execute `combat_status` selector. 

`combat_status` selector will execute `attack` sequence first. 
If hostile in attack range, then play attack animation, then quite attack sequence. I put a place holder waiter here, giving hostile sometime to leave the entity fov range (so entity can get back to patrol state).

If `attack` sequence fail because of player not inrange, then `chase` sequence is executed. It will simply let entity run towards player for 5 sec. If time limit is hit, then chase sequence will return `failure`. Since we are in a selector, `root` will continue to execute `patrol` nodes.

`Repeat` will execute `combat_status` selector in loop, until `TimeLimit` return `failure`.