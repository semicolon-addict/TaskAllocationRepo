# Workflow Engine

Goals: versioned templates, constrained steps, deterministic activation, parallel execution, visible
failure and stable history.

Approved step types: employee submission, department task, approval, document generation,
notification, timer, integration action, courier dispatch, manual verification and closure gate.

Definitions are reusable. Instances snapshot a fixed definition version. A task becomes ready only
when its stage is active, mandatory dependencies are satisfied, conditions evaluate true and required
case data exists. Closure is evaluated from explicit criteria, not a percentage.
