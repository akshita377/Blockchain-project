const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("DecentraBid", function () {
  async function deploy() {
    const [auctioneer, seller, buyer, other] = await ethers.getSigners();
    const Factory = await ethers.getContractFactory("DecentraBid");
    const contract = await Factory.deploy();
    await contract.waitForDeployment();
    await contract.connect(seller).registerMember("Seller", false);
    await contract.connect(buyer).registerMember("Buyer", false);
    await contract.connect(other).registerMember("Other Buyer", false);
    return { contract, auctioneer, seller, buyer, other };
  }

  it("registers a member and creates a vehicle listing", async function () {
    const { contract, seller } = await deploy();
    await contract.connect(seller).createListing(
      "Electric Car", "Demo vehicle", "VIN-1234", ethers.parseEther("1")
    );
    const item = await contract.getListing(1);
    expect(item.title).to.equal("Electric Car");
    expect(item.vehicleVin).to.equal("VIN-1234");
    expect(item.state).to.equal(0);
  });

  it("allows a buyer to offer and the seller to accept", async function () {
    const { contract, seller, buyer } = await deploy();
    await contract.connect(seller).createListing(
      "City Car", "Auction demo", "VIN-5678", ethers.parseEther("1")
    );
    await contract.connect(buyer).placeOffer(1, { value: ethers.parseEther("1.5") });
    await contract.connect(seller).acceptHighestOffer(1);
    const item = await contract.getListing(1);
    expect(item.state).to.equal(2);
    expect(item.highestBidder).to.equal(buyer.address);
  });

  it("rejects a bid below the starting price", async function () {
    const { contract, seller, buyer } = await deploy();
    await contract.connect(seller).createListing(
      "Demo", "Demo", "VIN-0001", ethers.parseEther("1")
    );
    await expect(
      contract.connect(buyer).placeOffer(1, { value: ethers.parseEther("0.5") })
    ).to.be.revertedWith("Offer below starting price");
  });
});
