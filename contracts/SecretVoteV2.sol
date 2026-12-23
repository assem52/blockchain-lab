// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SecretVoteV2 {
    // 1. phases
    enum Phase { Commit, Reveal, Ended }

    // 2. State Variables
    uint public constant DEPOSIT = 1 ether;

    bool public forfeitsWithdrawn;

    address public owner;
    Phase public phase;

    uint public commitEnd;
    uint public revealEnd;  

    string[] public candidates;
    uint[] public votes;

    mapping(address => bytes32) public commitments;
    mapping(address => bool) public revealed;

    // 3. Events
    event Committed(address indexed voter);
    event Revealed(address indexed voter, uint choice);
    event PhaseChanged(Phase phase);
    event Withdrawn(address to, uint amount);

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
    constructor(
        string[] memory _candidates, 
        uint commitDuration,
        uint revealDuration
        ) {
        require(commitDuration > 0 && revealDuration > 0, "zero duration");
        require(_candidates.length >= 2, "need at lease 2 candidates");
        owner = msg.sender;
        candidates = _candidates;
        votes = new uint[](_candidates.length);
        commitEnd = block.timestamp + commitDuration;
        revealEnd = commitEnd + revealDuration;

    }

    // 6. Hashing function
    function makeCommitment(uint choice, uint salt) public pure returns (bytes32) {
        return keccak256(abi.encode(choice, salt));
    }

    // 7. commit()
    function commit(bytes32 commitment) external payable inPhase(Phase.Commit) {
        require(block.timestamp < commitEnd, "commit closed");
        require(msg.value == DEPOSIT, "wrong deposit, please deposit 1 ETH");
        require(commitments[msg.sender] == bytes32(0), "already committed");
        require(commitment != bytes32(0), "empty commitment");

        commitments[msg.sender] = commitment;
        emit Committed(msg.sender);

    }

    // 8. reveal()
    function reveal(uint choice, uint salt) external inPhase(Phase.Reveal) { 
        require(block.timestamp < revealEnd, "reveal closed");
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
    function nextPhase() external {
    if (phase == Phase.Commit) {
        require(block.timestamp >= commitEnd, "too early");
        phase = Phase.Reveal;
    } 
    else if (phase == Phase.Reveal) {
        require(block.timestamp >= revealEnd, "too early");
        phase = Phase.Ended;
    } 
    else {
        revert("already ended");
    }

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

    function withdrawForfeited()
    external
    onlyOwner
    inPhase(Phase.Ended)
{
    require(!forfeitsWithdrawn, "already withdrawn");

    uint amount = address(this).balance;
    forfeitsWithdrawn = true;

    (bool sent, ) = payable(owner).call{value: amount}("");
    require(sent, "withdraw failed");

    emit Withdrawn(owner, amount);
}

}