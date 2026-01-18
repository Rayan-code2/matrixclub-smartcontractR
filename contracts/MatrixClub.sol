
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

contract MatrixClub {
    IERC20 public usdt;
    address public admin;

    uint256 constant JOIN_AMOUNT = 30e18;
    uint256 constant DIRECT_AMOUNT = 15e18;
    uint256 constant LEVEL_AMOUNT = 12e17;
    uint256 constant ADMIN_AMOUNT = 15e17;

    address[] public autopool;

    struct User {
        address sponsor;
        uint256 directs;
        bool active;
        uint256 cycle;
    }

    mapping(address => User) public users;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    constructor(address _usdt) {
        usdt = IERC20(_usdt);
        admin = msg.sender;
    }

    function join(address sponsor) external {
        require(!users[msg.sender].active, "Already active");

        usdt.transferFrom(msg.sender, address(this), JOIN_AMOUNT);

        users[msg.sender] = User(sponsor, 0, true, users[msg.sender].cycle + 1);

        usdt.transfer(admin, ADMIN_AMOUNT);

        if (sponsor != address(0)) {
            users[sponsor].directs++;
            if (users[sponsor].directs == 1) {
                autopool.push(sponsor);
            } else {
                usdt.transfer(sponsor, DIRECT_AMOUNT);
            }
        }

        address up = users[sponsor].sponsor;
        for (uint i = 2; i <= 10 && up != address(0); i++) {
            usdt.transfer(up, LEVEL_AMOUNT);
            up = users[up].sponsor;
        }

        if (autopool.length == 6) {
            address winner = autopool[0];
            usdt.transfer(winner, 70e18);
            usdt.transfer(admin, 5e18);
            users[winner].active = false;
            delete autopool;
        }
    }

    function distributePerformanceBonus(address[] calldata winners, uint256 totalAmount)
        external onlyAdmin
    {
        uint256 share = totalAmount / winners.length;
        for (uint i = 0; i < winners.length; i++) {
            usdt.transfer(winners[i], share);
        }
    }
}
