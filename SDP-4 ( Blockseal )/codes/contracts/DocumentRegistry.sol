// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract DocumentRegistry {
    address public admin;

    struct Document {
        bytes32 fileHash;
        bool exists;
        bool revoked;
    }

    mapping(bytes32 => Document) public documents;
    mapping(address => bool) public issuers;

    constructor() {
        admin = msg.sender;
        issuers[msg.sender] = true;
    }

    function registerDocument(bytes32 id, bytes32 fileHash) external {
        require(issuers[msg.sender], "Not authorized");
        require(!documents[id].exists, "Already registered");
        documents[id] = Document(fileHash, true, false);
    }

    function verifyDocument(bytes32 id, bytes32 fileHash) external view returns (uint8) {
        Document memory d = documents[id];
        if (!d.exists) return 0;
        if (d.revoked) return 2;
        if (d.fileHash != fileHash) return 3;
        return 1;
    }

    function revokeDocument(bytes32 id) external {
        Document storage d = documents[id];
        require(d.exists, "Not found");
        require(msg.sender == admin, "Only admin");
        require(!d.revoked, "Already revoked");
        d.revoked = true;
    }
}