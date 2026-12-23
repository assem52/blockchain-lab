# Blockchain Voting: Commit–Reveal

A Solidity implementation of two voting contracts demonstrating public voting and commit–reveal voting on the Ethereum Virtual Machine (EVM).

## Contracts

### NaiveVote

A basic voting contract.

- Supports three candidates, identified by indices `0`, `1`, and `2`.
- Each address can vote once.
- Rejects invalid candidate indices.
- Stores vote counts in a public array.

Votes are publicly observable through transaction data and contract state.

### SecretVote

A voting contract implementing a three-phase commit–reveal process.

**Commit**

- Voters submit a commitment hash.
- The commitment is calculated using `keccak256(abi.encode(choice, salt))`.
- Each voter sends a deposit of `1 ether`.
- Each address can commit once.

**Reveal**

- Voters submit their original choice and salt.
- The contract verifies the submitted values against the stored commitment.
- Valid votes are counted.
- Successful voters receive their deposits back.

**Ended**

- Only the contract owner can advance the voting phase.
- The winner can be queried after voting ends.
- No further commits or reveals are accepted.

## Implementation Details

The contracts demonstrate:

- Solidity state variables, mappings, arrays, and enums.
- Constructors and access control through modifiers.
- Transaction validation using `require`.
- Events and transaction logs.
- Keccak-256 hashing and ABI encoding.
- ETH transfers using low-level `call`.
- Transaction atomicity and reentrancy considerations.
- Iteration over stored vote counts.

## Requirements

- Remix IDE
- Solidity compiler compatible with `^0.8.24`
- Remix VM for local deployment and testing

No external dependencies are required.

## Running the Contracts

1. Open [Remix IDE](https://remix.ethereum.org/).
2. Create or open the project workspace.
3. Add the Solidity files under `contracts/`.
4. Compile each contract using a compatible Solidity compiler.
5. Select Remix VM as the deployment environment.
6. Deploy `NaiveVote` and test its voting restrictions.
7. Deploy `SecretVote` with a candidate array, for example:

   ```solidity
   ["Ahmed", "Sara", "Omar"]
   ```

8. Use separate Remix accounts to simulate the owner and voters.
9. Execute the commit, reveal, and end phases.
10. Query the winner after the contract reaches the `Ended` phase.

## Test Scenario

The SecretVote contract was tested with the following inputs:

| Account | Choice | Salt | Result |
|---|---:|---:|---|
| Account 2 | 1 | 83749201 | Successful reveal |
| Account 3 | 1 | 5512093 | Successful reveal |
| Account 4 | 2 | 777123 | Failed reveal using an incorrect salt |

Expected final result:

- Ahmed: 0 votes
- Sara: 2 votes
- Omar: 0 votes
- Account 2 and Account 3 receive their deposits back.
- Account 4's deposit remains in the contract.

## Limitations

- Commit–reveal hides choices only until they are revealed. Revealed votes are publicly observable.
- Voters who do not reveal lose their deposits.
- The current implementation has no mechanism to recover unrevealed deposits.
- The contract uses a fixed deposit of `1 ether`.
- The owner controls phase transitions and can delay the election indefinitely.
- Ties are resolved in favor of the candidate with the lowest index.
- The implementation is intended for educational purposes and has not undergone a security audit.

## Project Structure

```text
CommitReveal/
├── contracts/
│   ├── NaiveVote.sol
│   └── SecretVote.sol
└── README.md
```

## Scope

This project is an educational implementation of Solidity voting contracts. It demonstrates basic contract development, deployment, transaction execution, and commit–reveal mechanics using a local EVM environment.