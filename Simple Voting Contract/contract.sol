// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.28;

contract Voting {

    struct Candidate {
        uint256 id;
        string name;
        uint256 voteCount;
    }

    address public owner;

    uint256 public candidateCount;
    uint256 public totalVotes;

    bool public votingEnded;

    mapping(uint256 => Candidate) public candidates;
    mapping(address => bool) public hasVoted;

    event CandidateAdded(
        uint256 indexed candidateId,
        string name
    );

    event VoteCast(
        address indexed voter,
        uint256 indexed candidateId
    );

    event VotingEnded();

    constructor() {
        owner = msg.sender;
    }


    modifier onlyOwner() {
        require(msg.sender == owner, "Not contract owner");
        _;
    }


    function addCandidate(string memory _name) public onlyOwner
    {
        require(!votingEnded, "Voting has ended");
        require(bytes(_name).length > 0, "Name cannot be empty");

        candidateCount++;

        candidates[candidateCount] = Candidate({
            id: candidateCount,
            name: _name,
            voteCount: 0
        });

        emit CandidateAdded(candidateCount, _name);
    }


    function vote(uint256 _candidateId) public {

        require(!votingEnded, "Voting has ended");
        require(!hasVoted[msg.sender], "Already voted");
        require(
            _candidateId > 0 && _candidateId <= candidateCount,
            "Invalid candidate"
        );

        hasVoted[msg.sender] = true;

        candidates[_candidateId].voteCount++;

        totalVotes++;

        emit VoteCast(msg.sender, _candidateId);
    }


    function getCandidate(uint256 _candidateId) public view returns (Candidate memory)
    {
        require(
            _candidateId > 0 && _candidateId <= candidateCount,
            "Candidate does not exist"
        );

        return candidates[_candidateId];
    }

 
    function getCandidateCount() public view returns (uint256)
    {
        return candidateCount;
    }


    function checkVoted(address _voter) public view returns (bool)
    {
        return hasVoted[_voter];
    }


    function endVoting() public onlyOwner {
        require(!votingEnded, "Voting already ended");

        votingEnded = true;

        emit VotingEnded();
    }


    function getWinner() public view returns (uint256 winnerId, string memory winnerName, uint256 winnerVotes)
    {
        require(votingEnded, "Voting is still active");
        require(candidateCount > 0, "No candidates available");

        winnerId = 1;

        for (uint256 i = 2; i <= candidateCount; i++) {
            if (candidates[i].voteCount > candidates[winnerId].voteCount) {
                winnerId = i;
            }
        }

        winnerName = candidates[winnerId].name;
        winnerVotes = candidates[winnerId].voteCount;
    }
}