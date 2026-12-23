// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract NaiveVote {
    uint[3] public votes;
    mapping(address => bool) public hasVoted;

    function vote(uint choice) external {
        require(!hasVoted[msg.sender], "already voted");
        require(choice < 3, "invalid choice");

        hasVoted[msg.sender] = true;
        votes[choice] += 1;
    }
    
}