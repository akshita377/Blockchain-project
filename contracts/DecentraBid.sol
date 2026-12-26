// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DecentraBid
/// @notice Educational decentralized marketplace and vehicle auction.
contract DecentraBid {
    enum ListingState { Available, OfferPlaced, Accepted, Cancelled }

    struct Member {
        bool registered;
        bool isAuctioneer;
        string name;
    }

    struct Listing {
        uint256 id;
        string title;
        string description;
        string vehicleVin;
        address payable seller;
        address currentOwner;
        address highestBidder;
        uint256 startingPrice;
        uint256 highestOffer;
        ListingState state;
        bool exists;
    }

    struct Offer {
        address buyer;
        uint256 amount;
        uint256 createdAt;
        bool accepted;
        bool rejected;
    }

    address public contractOwner;
    uint256 public nextListingId = 1;

    mapping(address => Member) public members;
    mapping(uint256 => Listing) private listings;
    mapping(uint256 => Offer[]) private listingOffers;

    event MemberRegistered(address indexed member, string name, bool isAuctioneer);
    event ListingCreated(uint256 indexed listingId, address indexed seller, string vehicleVin);
    event OfferPlaced(uint256 indexed listingId, address indexed buyer, uint256 amount);
    event OfferAccepted(uint256 indexed listingId, address indexed buyer, uint256 amount);
    event OfferRejected(uint256 indexed listingId, address indexed buyer);
    event AuctionCompleted(uint256 indexed listingId, address indexed newOwner);

    modifier onlyRegistered() {
        require(members[msg.sender].registered, "Register first");
        _;
    }

    modifier listingExists(uint256 listingId) {
        require(listings[listingId].exists, "Listing does not exist");
        _;
    }

    constructor() {
        contractOwner = msg.sender;
        members[msg.sender] = Member(true, true, "Auctioneer");
        emit MemberRegistered(msg.sender, "Auctioneer", true);
    }

    function registerMember(string calldata name, bool asAuctioneer) external {
        require(!members[msg.sender].registered, "Already registered");
        require(bytes(name).length > 0, "Name required");
        members[msg.sender] = Member(true, asAuctioneer, name);
        emit MemberRegistered(msg.sender, name, asAuctioneer);
    }

    function createListing(
        string calldata title,
        string calldata description,
        string calldata vehicleVin,
        uint256 startingPrice
    ) external onlyRegistered returns (uint256) {
        require(bytes(title).length > 0, "Title required");
        require(bytes(vehicleVin).length > 0, "VIN/item code required");
        require(startingPrice > 0, "Starting price must be positive");

        uint256 id = nextListingId++;
        listings[id] = Listing({
            id: id,
            title: title,
            description: description,
            vehicleVin: vehicleVin,
            seller: payable(msg.sender),
            currentOwner: msg.sender,
            highestBidder: address(0),
            startingPrice: startingPrice,
            highestOffer: 0,
            state: ListingState.Available,
            exists: true
        });
        emit ListingCreated(id, msg.sender, vehicleVin);
        return id;
    }

    function placeOffer(uint256 listingId)
        external payable onlyRegistered listingExists(listingId)
    {
        Listing storage item = listings[listingId];
        require(item.state == ListingState.Available || item.state == ListingState.OfferPlaced,
            "Listing is not open");
        require(msg.sender != item.seller, "Seller cannot bid");
        require(msg.value >= item.startingPrice, "Offer below starting price");
        require(msg.value > item.highestOffer, "Offer must exceed highest offer");

        item.highestOffer = msg.value;
        item.highestBidder = msg.sender;
        item.state = ListingState.OfferPlaced;
        listingOffers[listingId].push(Offer(msg.sender, msg.value, block.timestamp, false, false));
        emit OfferPlaced(listingId, msg.sender, msg.value);
    }

    function acceptHighestOffer(uint256 listingId)
        external listingExists(listingId)
    {
        Listing storage item = listings[listingId];
        require(msg.sender == item.seller, "Only seller can accept");
        require(item.state == ListingState.OfferPlaced, "No offer to accept");
        require(item.highestBidder != address(0), "No bidder");
        item.state = ListingState.Accepted;

        Offer[] storage offers = listingOffers[listingId];
        for (uint256 i = offers.length; i > 0; i--) {
            if (offers[i - 1].buyer == item.highestBidder &&
                offers[i - 1].amount == item.highestOffer) {
                offers[i - 1].accepted = true;
                break;
            }
        }
        emit OfferAccepted(listingId, item.highestBidder, item.highestOffer);
    }

    function rejectHighestOffer(uint256 listingId)
        external listingExists(listingId)
    {
        Listing storage item = listings[listingId];
        require(msg.sender == item.seller, "Only seller can reject");
        require(item.state == ListingState.OfferPlaced, "No offer to reject");

        address rejectedBuyer = item.highestBidder;
        uint256 refundAmount = item.highestOffer;
        item.highestBidder = address(0);
        item.highestOffer = 0;
        item.state = ListingState.Available;

        Offer[] storage offers = listingOffers[listingId];
        for (uint256 i = offers.length; i > 0; i--) {
            if (offers[i - 1].buyer == rejectedBuyer &&
                offers[i - 1].amount == refundAmount && !offers[i - 1].rejected) {
                offers[i - 1].rejected = true;
                break;
            }
        }
        // This educational version records rejection. Ether refunds are handled
        // through withdrawRefunds in a production-grade escrow design.
        pendingRefunds[rejectedBuyer] += refundAmount;
        emit OfferRejected(listingId, rejectedBuyer);
    }

    mapping(address => uint256) public pendingRefunds;

    function withdrawRefund() external {
        uint256 amount = pendingRefunds[msg.sender];
        require(amount > 0, "No refund available");
        pendingRefunds[msg.sender] = 0;
        (bool sent, ) = payable(msg.sender).call{value: amount}("");
        require(sent, "Refund transfer failed");
    }

    function completeAuction(uint256 listingId)
        external listingExists(listingId)
    {
        Listing storage item = listings[listingId];
        require(msg.sender == item.seller, "Only seller can complete");
        require(item.state == ListingState.Accepted, "Offer not accepted");
        item.currentOwner = item.highestBidder;
        item.seller.transfer(item.highestOffer);
        emit AuctionCompleted(listingId, item.currentOwner);
    }

    function getListing(uint256 listingId)
        external view listingExists(listingId) returns (Listing memory)
    {
        return listings[listingId];
    }

    function getOfferCount(uint256 listingId)
        external view listingExists(listingId) returns (uint256)
    {
        return listingOffers[listingId].length;
    }

    function getOffer(uint256 listingId, uint256 index)
        external view listingExists(listingId) returns (Offer memory)
    {
        require(index < listingOffers[listingId].length, "Invalid offer index");
        return listingOffers[listingId][index];
    }
}
