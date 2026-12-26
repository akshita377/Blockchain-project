const hre = require("hardhat");

async function main() {
  const DecentraBid = await hre.ethers.getContractFactory("DecentraBid");
  const contract = await DecentraBid.deploy();
  await contract.waitForDeployment();
  console.log("DecentraBid deployed to:", await contract.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
