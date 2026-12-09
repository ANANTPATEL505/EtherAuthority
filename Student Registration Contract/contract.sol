// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.28;

contract StudentRegistration {

    struct Student {
        uint256 studentId;
        string name;
        uint256 age;
        string course;
        address walletAddress;
        bool isRegistered;
    }

    uint256 private nextStudentId = 1;

    mapping(uint256 => Student) private students;
    mapping(address => uint256) private walletToStudentId;

    event StudentRegistered(
        uint256 indexed studentId,
        string name,
        address indexed walletAddress
    );

    event StudentUpdated(
        uint256 indexed studentId,
        string name
    );


    function registerStudent(string memory _name,uint256 _age,string memory _course) public {

        require(!students[walletToStudentId[msg.sender]].isRegistered,
            "Student already registered");

        require(bytes(_name).length > 0, "Name cannot be empty");
        require(_age > 0, "Invalid age");
        require(bytes(_course).length > 0, "Course cannot be empty");

        uint256 studentId = nextStudentId++;

        students[studentId] = Student({
            studentId: studentId,
            name: _name,
            age: _age,
            course: _course,
            walletAddress: msg.sender,
            isRegistered: true
        });

        walletToStudentId[msg.sender] = studentId;

        emit StudentRegistered(studentId, _name, msg.sender);
    }


    function getStudent(uint256 _studentId) public view returns (Student memory)
    {
        require(students[_studentId].isRegistered,
            "Student does not exist");

        return students[_studentId];
    }


    function getStudentByAddress(address _wallet) public view returns (Student memory)
    {
        uint256 studentId = walletToStudentId[_wallet];

        require(students[studentId].isRegistered,
            "Student does not exist");

        return students[studentId];
    }

    function updateStudent( string memory _name, uint256 _age, string memory _course
    ) public {

        uint256 studentId = walletToStudentId[msg.sender];

        require(students[studentId].isRegistered,
            "Student not registered");

        require(bytes(_name).length > 0, "Name cannot be empty");
        require(_age > 0, "Invalid age");
        require(bytes(_course).length > 0, "Course cannot be empty");

        students[studentId].name = _name;
        students[studentId].age = _age;
        students[studentId].course = _course;

        emit StudentUpdated(studentId, _name);
    }

    function isStudentRegistered(address _wallet) public view returns (bool)
    {
        return students[walletToStudentId[_wallet]].isRegistered;
    }
}