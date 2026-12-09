// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.28;

contract InternshipTaskStatus {

    address public owner;

    uint256 public taskCount;

    enum Status {
        Pending,
        InProgress,
        Completed
    }

    struct Task {
        uint256 taskId;
        string title;
        string description;
        address assignedTo;
        Status status;
        uint256 createdAt;
    }

    mapping(uint256 => Task) public tasks;

    mapping(address => uint256[]) private internTasks;

    event TaskCreated(
        uint256 indexed taskId,
        string title,
        address indexed assignedTo
    );

    event TaskStatusUpdated(
        uint256 indexed taskId,
        Status newStatus
    );

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    constructor() {
        owner = msg.sender;
    }


    function createTask(string memory _title,string memory _description,address _assignedTo) public onlyOwner {

        require(bytes(_title).length > 0, "Title cannot be empty");
        require(bytes(_description).length > 0, "Description cannot be empty");
        require(_assignedTo != address(0), "Invalid intern address");

        taskCount++;

        tasks[taskCount] = Task({
            taskId: taskCount,
            title: _title,
            description: _description,
            assignedTo: _assignedTo,
            status: Status.Pending,
            createdAt: block.timestamp
        });

        internTasks[_assignedTo].push(taskCount);

        emit TaskCreated(taskCount, _title, _assignedTo);
    }


    function updateTaskStatus(uint256 _taskId,Status _newStatus) public {

        require(_taskId > 0 && _taskId <= taskCount, "Task does not exist");

        Task storage task = tasks[_taskId];

        require(
            msg.sender == task.assignedTo,
            "Only assigned intern can update task"
        );

        require(
            task.status != Status.Completed,
            "Task already completed"
        );

        require(
            uint256(_newStatus) <= uint256(Status.Completed),
            "Invalid task status"
        );

        require(
            uint256(_newStatus) == uint256(task.status) + 1,
            "Invalid status transition"
        );

        task.status = _newStatus;

        emit TaskStatusUpdated(_taskId, _newStatus);
    }


    function getTask(uint256 _taskId) public view returns (Task memory)
    {
        require(_taskId > 0 && _taskId <= taskCount, "Task does not exist");

        return tasks[_taskId];
    }


    function getInternTasks(address _intern) public view returns (uint256[] memory)
    {
        return internTasks[_intern];
    }


    function getTotalTasks() public view returns (uint256)
    {
        return taskCount;
    }


    function isTaskCompleted(uint256 _taskId) public view returns (bool)
    {
        require(_taskId > 0 && _taskId <= taskCount, "Task does not exist");

        return tasks[_taskId].status == Status.Completed;
    }
}