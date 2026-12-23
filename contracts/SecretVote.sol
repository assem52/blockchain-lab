// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SecretVote {
    // 1. phases
    enum Phase { Commit, Reveal, Ended }

    // 2. State Variables
    uint public constant DEPOSIT = 1 ether;

    address public owner;
    Phase public phase;

    string[] public candidates;
    uint[] public votes;

    mapping(address => bytes32) public commitments;
    mapping(address => bool) public revealed;

    // 3. Events
    event Committed(address indexed voter);
    event Revealed(address indexed voter, uint choice);
    event PhaseChanged(Phase phase);

    // 4. modifiers
    modifier onlyOwner(){
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier inPhase(Phase p){
        require(phase == p, "wrong phase");
        _;
    }

    // 5. Constructor 
    constructor(string[] memory _candidates) {
        require(_candidates.length >= 2, "need at lease 2 candidates");
        owner = msg.sender;
        candidates = _candidates;
        votes = new uint[](_candidates.length);
    }

    // 6. Hashing function
    function makeCommitment(uint choice, uint salt) public pure returns (bytes32) {
        return keccak256(abi.encode(choice, salt));
    }

    // 7. commit()
    function commit(bytes32 commitment) external payable inPhase(Phase.Commit) {
        require(msg.value == DEPOSIT, "wrong deposit, please deposit 1 ETH");
        require(commitments[msg.sender] == bytes32(0), "already committed");
        require(commitment != bytes32(0), "empty commitment");

        commitments[msg.sender] = commitment;
        emit Committed(msg.sender);
    }

    // 8. reveal()
    function reveal(uint choice, uint salt) external inPhase(Phase.Reveal) { 
        require(commitments[msg.sender] != bytes32(0), "no commitment");
        require(!revealed[msg.sender], "already revealed");

        require(makeCommitment(choice, salt) == commitments[msg.sender], 
        "does not match commitment");

        require(choice < candidates.length, "invalid choice");

        revealed[msg.sender] = true;
        votes[choice] += 1;
        emit Revealed(msg.sender, choice);

        // refund the ETH
        (bool sent, ) = payable(msg.sender).call{value: DEPOSIT}("");
        require(sent, "refund failed");
    }

    // next phase transition 
    function nextPhase() external onlyOwner {
    require(phase != Phase.Ended, "already ended");
    phase = Phase(uint(phase) + 1);
    emit PhaseChanged(phase);
    }

    // winner() calc
    function winner() external view inPhase(Phase.Ended)
        returns (string memory name, uint count)
    {
        uint best = 0;

        for (uint i = 1; i < votes.length; i++){
            if (votes[i] > votes[best]){
                best = i;
            }
        }

        return (candidates[best], votes[best]);
    }

}