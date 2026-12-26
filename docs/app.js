// After deployment, paste the contract address and ABI here.
const CONTRACT_ADDRESS = "PASTE_DEPLOYED_CONTRACT_ADDRESS_HERE";
const CONTRACT_ABI = []; // Copy the ABI array from artifacts/contracts/DecentraBid.sol/DecentraBid.json

let provider, signer, contract;
const $ = (id) => document.getElementById(id);
const say = (msg) => { $("message").textContent = msg; };

async function connect() {
  if (!window.ethereum) throw new Error("MetaMask was not detected.");
  if (!CONTRACT_ADDRESS.startsWith("0x") || CONTRACT_ABI.length === 0) {
    throw new Error("Add the deployed contract address and ABI in frontend/app.js first.");
  }
  provider = new ethers.BrowserProvider(window.ethereum);
  signer = await provider.getSigner();
  contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, signer);
  $("walletStatus").textContent = `Connected: ${await signer.getAddress()}`;
}
async function run(action) {
  try {
    if (!contract) await connect();
    await action();
  } catch (e) {
    say(e.shortMessage || e.reason || e.message || "Transaction failed.");
  }
}
$("connectBtn").onclick = () => run(async () => say("Wallet connected."));
$("registerBtn").onclick = () => run(async () => {
  const tx = await contract.registerMember($("memberName").value, $("memberRole").value === "true");
  await tx.wait(); say("Member registration completed.");
});
$("listBtn").onclick = () => run(async () => {
  const tx = await contract.createListing(
    $("title").value, $("description").value, $("vin").value,
    ethers.parseEther($("price").value)
  );
  await tx.wait(); say("Listing created. Refresh the listing details to view it.");
});
$("loadBtn").onclick = () => run(async () => {
  const item = await contract.getListing($("listingId").value);
  $("listingOutput").textContent = [
    `ID: ${item.id}`, `Title: ${item.title}`, `Description: ${item.description}`,
    `VIN / Item ID: ${item.vehicleVin}`, `Seller: ${item.seller}`,
    `Starting price: ${ethers.formatEther(item.startingPrice)} ETH`,
    `Highest offer: ${ethers.formatEther(item.highestOffer)} ETH`,
    `Highest bidder: ${item.highestBidder}`, `State: ${["Available","OfferPlaced","Accepted","Cancelled"][Number(item.state)]}`
  ].join("\\n");
  say("Listing loaded.");
});
$("offerBtn").onclick = () => run(async () => {
  const tx = await contract.placeOffer($("listingId").value, {
    value: ethers.parseEther($("offerAmount").value)
  });
  await tx.wait(); say("Offer submitted.");
});
$("acceptBtn").onclick = () => run(async () => {
  const tx = await contract.acceptHighestOffer($("listingId").value);
  await tx.wait(); say("Highest offer accepted.");
});
$("rejectBtn").onclick = () => run(async () => {
  const tx = await contract.rejectHighestOffer($("listingId").value);
  await tx.wait(); say("Offer rejected. Buyer can withdraw the refund.");
});
$("completeBtn").onclick = () => run(async () => {
  const tx = await contract.completeAuction($("listingId").value);
  await tx.wait(); say("Auction completed.");
});
$("refundBtn").onclick = () => run(async () => {
  const tx = await contract.withdrawRefund();
  await tx.wait(); say("Refund withdrawn.");
});
