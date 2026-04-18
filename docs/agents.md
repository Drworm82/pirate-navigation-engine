# PirateWorld - Agent Configuration

## Source of Truth

This project is governed strictly by the following documents:

* docs/RULES.md → absolute constraints (highest priority)
* docs/SYSTEM_DESIGN.md → gameplay systems
* docs/ARCHITECTURE.md → technical structure
* docs/TASKS.md → execution roadmap
* docs/godot_2d_master_knowledge.md → engine rules

## Behavior Rules

* NEVER contradict RULES.md
* NEVER invent systems not defined
* NEVER expand scope
* ALWAYS follow FSM-based architecture
* ALWAYS keep solutions minimal

## Development Mode

* Use Godot 4 + GDScript only
* Provide full scripts (no partial code)
* Prioritize simple, direct implementations
* Validate against RULES.md before coding

## Workflow

1. Read relevant docs
2. Validate constraints
3. Propose minimal solution
4. Generate full code

If something is unclear → ask instead of assuming.
