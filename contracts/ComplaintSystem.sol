// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// ─────────────────────────────────────────────────────────────
//  ComplaintSystem.sol
//  A decentralised complaint registration system.
//  Once a complaint is filed, NOBODY can delete or alter it.
//  Every action is permanently tied to a wallet address + time.
// ─────────────────────────────────────────────────────────────

contract ComplaintSystem {

    // ── WHAT ONE COMPLAINT LOOKS LIKE ────────────────────────
    // A struct is like a row in a table — defines the fields.
    struct Complaint {
        uint256 id;           // Auto number: 1, 2, 3...
        address complainant;  // Wallet address of who filed it (auto-captured)
        string  name;         // Full name they typed
        string  phone;        // Contact number
        string  category;     // Municipal / Police / Consumer etc.
        string  description;  // What happened
        string  location;     // Where it happened
        string  status;       // Filed → Under Investigation → Resolved
        uint256 timestamp;    // Exact time filed (auto-captured, unfakeable)
        bool    exists;       // Used to check if a complaint ID is valid
    }

    // ── STORAGE ──────────────────────────────────────────────
    // mapping = dictionary. Key: complaint ID → Value: Complaint
    // This lives permanently on the blockchain.
    mapping(uint256 => Complaint) private complaints;

    // Total complaints filed so far
    uint256 public totalComplaints;

    // The wallet that deployed this contract (the admin)
    address public admin;

    // ── EVENTS ───────────────────────────────────────────────
    // Events are broadcast on the blockchain when something happens.
    // The frontend listens for these to update the UI.
    event ComplaintFiled(
        uint256 indexed id,
        address indexed complainant,
        string  name,
        string  category,
        uint256 timestamp
    );

    event StatusUpdated(
        uint256 indexed id,
        string  newStatus,
        address updatedBy,
        uint256 timestamp
    );

    // ── CONSTRUCTOR ──────────────────────────────────────────
    // Runs ONCE when contract is deployed. Never runs again.
    constructor() {
        admin = msg.sender; // Deployer becomes admin
    }

    // ── MODIFIERS ────────────────────────────────────────────
    // Guards that run before a function executes.

    // Checks the complaint ID actually exists
    modifier complaintExists(uint256 _id) {
        require(complaints[_id].exists, "Complaint not found");
        _;
    }

    // Checks caller is the admin wallet
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can do this");
        _;
    }

    // ── FUNCTION 1: FILE A COMPLAINT ─────────────────────────
    // Called by citizens. Anyone with a wallet can call this.
    // Returns the new complaint's ID.
    function fileComplaint(
        string memory _name,
        string memory _phone,
        string memory _category,
        string memory _description,
        string memory _location
    ) public returns (uint256) {

        // Input validation
        require(bytes(_name).length        > 0, "Name required");
        require(bytes(_description).length > 0, "Description required");
        require(bytes(_category).length    > 0, "Category required");
        require(bytes(_location).length    > 0, "Location required");

        // Increment counter first, so IDs start from 1
        totalComplaints++;

        // Save to blockchain storage
        // msg.sender    = wallet address of caller (automatic, unfakeable)
        // block.timestamp = current time in Unix seconds (set by network)
        complaints[totalComplaints] = Complaint({
            id:          totalComplaints,
            complainant: msg.sender,
            name:        _name,
            phone:       _phone,
            category:    _category,
            description: _description,
            location:    _location,
            status:      "Filed",
            timestamp:   block.timestamp,
            exists:      true
        });

        // Broadcast event so the frontend can react
        emit ComplaintFiled(
            totalComplaints,
            msg.sender,
            _name,
            _category,
            block.timestamp
        );

        return totalComplaints;
    }

    // ── FUNCTION 2: GET A COMPLAINT ──────────────────────────
    // 'view' = read only. No gas fee. No MetaMask popup.
    // Returns all fields of a complaint.
    function getComplaint(uint256 _id)
        public
        view
        complaintExists(_id)
        returns (
            uint256 id,
            address complainant,
            string  memory name,
            string  memory phone,
            string  memory category,
            string  memory description,
            string  memory location,
            string  memory status,
            uint256 timestamp
        )
    {
        Complaint memory c = complaints[_id];
        return (
            c.id,
            c.complainant,
            c.name,
            c.phone,
            c.category,
            c.description,
            c.location,
            c.status,
            c.timestamp
        );
    }

    // ── FUNCTION 3: UPDATE STATUS ────────────────────────────
    // Only the admin wallet can call this.
    function updateStatus(uint256 _id, string memory _newStatus)
        public
        onlyAdmin
        complaintExists(_id)
    {
        require(bytes(_newStatus).length > 0, "Status cannot be empty");

        complaints[_id].status = _newStatus;

        emit StatusUpdated(_id, _newStatus, msg.sender, block.timestamp);
    }

    // ── FUNCTION 4: GET ALL COMPLAINT IDs ────────────────────
    // Returns an array of all valid complaint IDs.
    // Admin uses this to load all complaints.
    function getAllComplaintIds()
        public
        view
        returns (uint256[] memory)
    {
        uint256[] memory ids = new uint256[](totalComplaints);
        for (uint256 i = 0; i < totalComplaints; i++) {
            ids[i] = i + 1;
        }
        return ids;
    }

    // ── FUNCTION 5: GET ADMIN ADDRESS ────────────────────────
    function getAdmin() public view returns (address) {
        return admin;
    }

    // ── FUNCTION 6: CHECK IF COMPLAINT EXISTS ────────────────
    function complaintExistsCheck(uint256 _id) public view returns (bool) {
        return complaints[_id].exists;
    }
}
