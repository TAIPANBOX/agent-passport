Feature: An agent's risk level and the fate of a tool call have registered names

  @decided 2026-12-29: Idryx states one risk level per agent, with `unknown` and never
  `baseline` when there is no data, and TokenFuse says when a brokered tool call was
  cancelled or ended with no answer (SPEC 6.2). Each scenario below names the gate
  that holds it.

  Scenario: the registry accepts agent_risk from idryx
    Given an event line with source "idryx" and type "agent_risk"
    When the registry check reads that line against SPEC 6.2
    Then the check passes, because the idryx row lists that type
    # @gate: scripts/artifacts-match-registry.sh

  Scenario: an agent_risk record says a claim of the agent's name took baseline away
    Given the example record with level "unknown", a run_id, and a reason of the form "claimed:<detector>:<severity>"
    When the examples are checked against the event schemas and the registry
    Then the record is accepted, because the third form of a reason is additive
    # @gate: scripts/version-compatibility.sh

  Scenario: the registry accepts the two tool call records from tokenfuse
    Given event lines of type "tool_call_cancelled" and "tool_call_outcome" with source "tokenfuse"
    When the registry check reads those lines against SPEC 6.2
    Then the check passes, and one of those types attributed to another source is refused
    # @gate: scripts/artifacts-match-registry.sh

  Scenario: README's copy lists the same new types as SPEC 6.2
    Given README's registry table and SPEC 6.2's registry table
    When the registry check compares the tokenfuse and idryx rows
    Then they agree, and a README copy that drops one of the three types fails
    # @gate: scripts/artifacts-match-registry.sh
