// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./IERC20.sol";

contract ERC20 is IERC20 {

    string ercName;
    string ercSymbol;
    uint8 ercDecimals;
    uint256 ercTotalSupply;
    mapping(address => uint256) balances;
    mapping(address => mapping(address => uint256)) approves;

    address public owner;

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        ercName = _name;    
        ercSymbol = _symbol;
        ercDecimals = _decimals;
        owner = msg.sender;
    }

    function name() external view returns (string memory) {
        return ercName;
    }

    function symbol() external view returns (string memory) {
        return ercSymbol;
    }

    function decimals() external view returns (uint8) {
        return ercDecimals;
    }

    function totalSupply() external view returns (uint256) {
        return ercTotalSupply;
    }

    function balanceOf(address _owner) external view returns (uint256 balance) {
        return balances[_owner];
    }

    function transfer(
        address _to,
        uint256 _value
    ) external emptyAddress(_to) returns (bool success) {
        require(_value > 0, unicode"转账金额必须>0");
        require(balances[msg.sender] >= _value, unicode"当前账户余额不足");
        balances[msg.sender] -= _value;
        balances[_to] += _value;
        return true;
    }

    function transferFrom(
        address _from,
        address _to,
        uint256 _value
    ) external emptyAddress(_to) returns (bool success) {
        require(_value > 0, unicode"授权金额必须>0");
        require(balances[_from] >= _value, unicode"额度不足");
        // 授权额度扣减
        approves[_from][msg.sender] -= _value;
        // 转账
        balances[_from] -= _value;
        balances[_to] += _value;

        emit Transfer(_from, _to, _value);
        return true;
    }

    function approve(
        address _spender,
        uint256 _value
    ) external emptyAddress(_spender) returns (bool success) {
        require(_value > 0, unicode"授权金额必须>0");
        require(balances[msg.sender] >= _value, unicode"授权额度不足");

        approves[msg.sender][_spender] = _value;

        emit Approval(msg.sender,_spender, _value);
        return true;
    }

    function allowance(
        address _owner,
        address _spender
    ) external view returns (uint256 remaining) {
        return approves[_owner][_spender];
    }

    
    modifier emptyAddress(address _addr) {
        require(_addr != address(0), unicode"地址不能为空地址");
        _;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, unicode"仅管理员可以操作");
        _;
    }

    function mint(address _to, uint256 _value) public onlyOwner() emptyAddress(_to) {
        require(_value > 0, unicode"授权金额必须>0");
        balances[_to] += _value;
        ercTotalSupply += _value;
        emit Transfer(msg.sender, _to, _value);
    }

}