// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title Basic Calculator
 * @dev A simple calculator smart contract that performs basic arithmetic operations
 * @author Your Name
 */
contract Project {
    
    // Events to log operations
    event OperationPerformed(
        address indexed user,
        string operation,
        int256 operand1,
        int256 operand2,
        int256 result,
        uint256 timestamp
    );
    
    event SingleOperationPerformed(
        address indexed user,
        string operation,
        int256 operand,
        int256 result,
        uint256 timestamp
    );

    // Struct to store calculation history
    struct Calculation {
        address user;
        string operation;
        int256 operand1;
        int256 operand2;
        int256 result;
        uint256 timestamp;
    }

    // Array to store calculation history
    Calculation[] public calculationHistory;
    
    // Mapping to track user's calculation count
    mapping(address => uint256) public userCalculationCount;

    /**
     * @dev Performs basic arithmetic operations (addition, subtraction, multiplication)
     * @param _operand1 First number
     * @param _operand2 Second number
     * @param _operation Operation type: "add", "subtract", "multiply"
     * @return result The result of the arithmetic operation
     */
    function calculate(
        int256 _operand1, 
        int256 _operand2, 
        string memory _operation
    ) public returns (int256 result) {
        
        bytes32 operationHash = keccak256(abi.encodePacked(_operation));
        
        if (operationHash == keccak256(abi.encodePacked("add"))) {
            result = _operand1 + _operand2;
        } else if (operationHash == keccak256(abi.encodePacked("subtract"))) {
            result = _operand1 - _operand2;
        } else if (operationHash == keccak256(abi.encodePacked("multiply"))) {
            result = _operand1 * _operand2;
        } else {
            revert("Invalid operation. Use: add, subtract, multiply");
        }

        // Store calculation in history
        calculationHistory.push(Calculation({
            user: msg.sender,
            operation: _operation,
            operand1: _operand1,
            operand2: _operand2,
            result: result,
            timestamp: block.timestamp
        }));

        // Increment user's calculation count
        userCalculationCount[msg.sender]++;

        // Emit event
        emit OperationPerformed(
            msg.sender, 
            _operation, 
            _operand1, 
            _operand2, 
            result, 
            block.timestamp
        );

        return result;
    }

    /**
     * @dev Performs division operation with precision handling
     * @param _dividend The number to be divided
     * @param _divisor The number to divide by
     * @return quotient The result of division
     * @return remainder The remainder of division
     */
    function divide(
        int256 _dividend, 
        int256 _divisor
    ) public returns (int256 quotient, int256 remainder) {
        require(_divisor != 0, "Division by zero is not allowed");

        quotient = _dividend / _divisor;
        remainder = _dividend % _divisor;

        // Store calculation in history
        calculationHistory.push(Calculation({
            user: msg.sender,
            operation: "divide",
            operand1: _dividend,
            operand2: _divisor,
            result: quotient,
            timestamp: block.timestamp
        }));

        // Increment user's calculation count
        userCalculationCount[msg.sender]++;

        // Emit event
        emit OperationPerformed(
            msg.sender, 
            "divide", 
            _dividend, 
            _divisor, 
            quotient, 
            block.timestamp
        );

        return (quotient, remainder);
    }

    /**
     * @dev Performs power operation (exponentiation)
     * @param _base The base number
     * @param _exponent The exponent (must be non-negative)
     * @return result The result of base^exponent
     */
    function power(int256 _base, uint256 _exponent) public returns (int256 result) {
        require(_exponent >= 0, "Exponent must be non-negative");

        result = 1;
        int256 base = _base;

        // Efficient exponentiation using binary method
        for (uint256 i = _exponent; i > 0; i /= 2) {
            if (i % 2 == 1) {
                result *= base;
            }
            base *= base;
        }

        // Store calculation in history
        calculationHistory.push(Calculation({
            user: msg.sender,
            operation: "power",
            operand1: _base,
            operand2: int256(_exponent),
            result: result,
            timestamp: block.timestamp
        }));

        // Increment user's calculation count
        userCalculationCount[msg.sender]++;

        // Emit event
        emit OperationPerformed(
            msg.sender, 
            "power", 
            _base, 
            int256(_exponent), 
            result, 
            block.timestamp
        );

        return result;
    }

    // View functions for accessing data

    /**
     * @dev Get total number of calculations performed
     * @return The total count of calculations
     */
    function getTotalCalculations() public view returns (uint256) {
        return calculationHistory.length;
    }

    /**
     * @dev Get calculation history for a specific user
     * @param _user The user's address
     * @return count The number of calculations by the user
     */
    function getUserCalculationCount(address _user) public view returns (uint256) {
        return userCalculationCount[_user];
    }

    /**
     * @dev Get the latest calculation result
     * @return The most recent calculation details
     */
    function getLatestCalculation() public view returns (
        address user,
        string memory operation,
        int256 operand1,
        int256 operand2,
        int256 result,
        uint256 timestamp
    ) {
        require(calculationHistory.length > 0, "No calculations performed yet");
        
        Calculation memory latest = calculationHistory[calculationHistory.length - 1];
        return (
            latest.user,
            latest.operation,
            latest.operand1,
            latest.operand2,
            latest.result,
            latest.timestamp
        );
    }

    /**
     * @dev Get calculation by index
     * @param _index The index of the calculation
     * @return The calculation details at the given index
     */
    function getCalculationByIndex(uint256 _index) public view returns (
        address user,
        string memory operation,
        int256 operand1,
        int256 operand2,
        int256 result,
        uint256 timestamp
    ) {
        require(_index < calculationHistory.length, "Index out of bounds");
        
        Calculation memory calc = calculationHistory[_index];
        return (
            calc.user,
            calc.operation,
            calc.operand1,
            calc.operand2,
            calc.result,
            calc.timestamp
        );
    }
}
