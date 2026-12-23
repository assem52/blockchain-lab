# Blockchain Voting: Commit–Reveal

A Solidity voting exercise implemented in Remix. The project compares a basic public voting contract with a commit–reveal design, then extends the latter with deadline-based phase transitions and forfeited-deposit handling.

## Contracts

### NaiveVote

A basic voting contract where voters submit their choices directly.

- Each address can vote once.
- Votes are immediately visible on-chain.
- Candidate choices are represented by array indexes.

### SecretVote

Implements commit–reveal voting.

- Voters submit a hash of their choice and salt during the commit phase.
- Voters reveal the original choice and salt during the reveal phase.
- The contract verifies the hash before counting the vote.
- A deposit is refunded after a successful reveal.
- The owner advances the voting phases.

### SecretVoteV2

Extends the commit–reveal implementation with deadline enforcement and forfeited-deposit withdrawal.

- Commit and reveal deadlines are stored in the contract.
- Commitments and reveals are rejected after their respective deadlines.
- Anyone can call `nextPhase()` once the relevant deadline has passed.
- Unrevealed deposits become forfeited.
- The owner can withdraw the forfeited balance once voting has ended.
- A withdrawal flag prevents repeated withdrawals.
- State is updated before sending Ether to prevent re-entrant withdrawals.

## Implementation

- Solidity `^0.8.24`
- Remix IDE
- Remix VM for local deployment and testing
- Keccak-256 commitments using `abi.encode(choice, salt)`

## Running the Contracts

1. Open the project in Remix.
2. Select the appropriate Solidity compiler version.
3. Compile the contract.
4. Select Remix VM as the deployment environment.
5. Deploy with at least two candidate names.
6. Interact with the deployed contract using the generated functions.

## Testing

The contracts were tested in Remix VM using multiple accounts.

The tests covered:

- Successful and duplicate voting.
- Commitments and valid reveals.
- Rejection of incorrect reveal data.
- Phase transitions and deadline enforcement.
- Rejection of commits and reveals after their deadlines.
- Permissionless phase advancement after deadlines.
- Rejection of withdrawals by non-owners.
- Successful withdrawal of forfeited deposits.
- Rejection of repeated withdrawals.

## Limitations

- Revealed votes are public on-chain; commit–reveal does not provide permanent ballot secrecy.
- Voters who fail to reveal forfeit their deposits.
- In V2, forfeited deposits are transferred to the owner, creating a potential incentive conflict.
- A safer design could direct forfeited funds to a predefined independent address.
- The contracts are educational examples and have not been audited for production use.