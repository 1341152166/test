//SPDX-License-Identifier: MIT
pragma solidity ^0.8.6;

import "./IBRC20.sol";

interface IUSDS is IBRC20 {
    event Mint(address indexed account, uint256 amount);
    event Burn(address indexed account, uint256 amount);

    /**
    * @dev User transfers USDT, contract casting corresponding quantity of USDS
        Require users to authorize USDT corresponding to the contract amount
    *
    * @param amount uint256 The number of USDTs to be transferred and the number of USDS to be cast
    */
    function mint(uint256 amount) external;

    /**
    * @dev User redeems USDT and destroys USDS in account
    *
    * @param amount uint256 USDS destruction quantity, USDT acquisition quantity
    */
    function burn(uint256 amount) external;
}

contract USDS is IUSDS {
    string public constant name = " ";
    string public constant symbol = "USDS";
    
    uint8 public constant decimals = 18;
    uint256 public override totalSupply;

    address constant USDT = 0xD5BE6382Fd26ca585585364c58125242B0066195; // Test U's contract address
    
    mapping (address => uint256) balances;
    mapping (address => mapping (address => uint256)) allowances;
    
    function balanceOf(address account) external view override returns(uint256 balance) {
        balance = balances[account];
    }
    
    function allowance(address account, address spender) external view override returns(uint256){
        return allowances[account][spender];
    }
    
    function transfer(address recipient, uint256 amount) public override returns(bool success) {
        require(amount > 0, "USDS: amount must be greater than 0");
        require(balances[msg.sender] >= amount, "USDS: Insufficient balance");
        
        balances[msg.sender] -= amount;
        balances[recipient] += amount;
        emit Transfer(msg.sender, recipient, amount);
        success = true;
    }
    
    function approve(address spender, uint256 amount) external override returns(bool success) {
        allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        success = true;
    }
    
    function transferFrom(address sender, address recipient, uint256 amount) external override returns(bool success){
        require(amount > 0, "USDS: amount must be greater than 0");
        require(allowances[sender][msg.sender] >= amount, "USDS:Insufficient authorization");
        require(balances[sender] >= amount, "USDS:Insufficient balance");
        
        allowances[sender][msg.sender] -= amount;
        balances[sender] -= amount;
        balances[recipient] += amount;
        emit Transfer(sender, recipient, amount);
        success = true;
    }

    function mint(uint256 amount) external override {
        require(amount>0, "USDS: amount must be greater than 0");

        IBRC20(USDT).transferFrom(msg.sender, address(this), amount);
        uint256 usdsAmount = amount * 1e12;
        balances[msg.sender] += usdsAmount;
        totalSupply += usdsAmount;

        emit Mint(msg.sender, usdsAmount);
    }

    function burn(uint256 amount) external override {
        require(amount>0, "USDS: amount must be greater than 0");

        uint256 usdtAmount = amount / 1e12;
        require(usdtAmount > 0, "USDS: amount too small");

        transfer(address(0), amount);
        require(IBRC20(USDT).transfer(msg.sender, usdtAmount), "USDS: USDT transfer failed");

        emit Burn(msg.sender, amount);
    }
}