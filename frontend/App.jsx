
import { useState } from "react";
import { ethers } from "ethers";

const CONTRACT = "PASTE_CONTRACT_ADDRESS";
const ABI = [];

export default function App() {
  const [ref, setRef] = useState("");

  async function connect() {
    await window.ethereum.request({ method: "eth_requestAccounts" });
  }

  async function join() {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const contract = new ethers.Contract(CONTRACT, ABI, signer);
    await contract.join(ref);
    alert("Joined");
  }

  return (
    <div>
      <h2>MatrixClub Test</h2>
      <button onClick={connect}>Connect Wallet</button>
      <input placeholder="Sponsor address" onChange={e => setRef(e.target.value)} />
      <button onClick={join}>Join</button>
    </div>
  );
}
