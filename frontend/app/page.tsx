'use client';

import { useState, useEffect } from 'react';
import { WagmiProvider, useAccount, useWriteContract } from 'wagmi';
import { sepolia } from 'wagmi/chains';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { parseEther } from 'viem';

// ==========================================
// 1. RAINBOWKIT IMPORTS
// ==========================================
import '@rainbow-me/rainbowkit/styles.css';
import {
  getDefaultConfig,
  RainbowKitProvider,
  ConnectButton,
  darkTheme,
} from '@rainbow-me/rainbowkit';

// ==========================================
// 2. CONFIG & CONTRACT DATA
// ==========================================
const config = getDefaultConfig({
  appName: 'NexusStream',
  projectId: 'c02c0caeeed4e7f86d63259dd1821017', 
  chains: [sepolia],
  ssr: true, 
});

const queryClient = new QueryClient();

const CONTRACT_ADDRESS = '0x1d0A3B3175a9a399D7Dc28Ea656EA2d5E3483EF8';

// Minimal ABI for just the createStream function
const nexusStreamABI = [
  {
    "inputs": [
      { "internalType": "address", "name": "_developer", "type": "address" },
      { "internalType": "uint256", "name": "_duration", "type": "uint256" }
    ],
    "name": "createStream",
    "outputs": [{ "internalType": "bytes32", "name": "streamId", "type": "bytes32" }],
    "stateMutability": "payable",
    "type": "function"
  }
] as const;

// ==========================================
// 3. THE UI COMPONENT
// ==========================================
function NexusStreamUI() {
  const [isMounted, setIsMounted] = useState(false);
  const { isConnected } = useAccount();
  const { writeContract, isPending, isSuccess, error } = useWriteContract();
  
  const [developerAddress, setDeveloperAddress] = useState('');
  const [amount, setAmount] = useState('');
  const [durationDays, setDurationDays] = useState('30');

  useEffect(() => {
    setIsMounted(true);
  }, []);

  const handleCreateStream = () => {
    if (!isConnected) {
      alert("Please connect your wallet first");
      return;
    }
    if (!developerAddress || !amount) {
      alert("Please fill all fields");
      return;
    }

    const durationSeconds = parseInt(durationDays) * 24 * 60 * 60;

    // Trigger the real Web3 transaction!
    writeContract({
      address: CONTRACT_ADDRESS,
      abi: nexusStreamABI,
      functionName: 'createStream',
      args: [developerAddress as `0x${string}`, BigInt(durationSeconds)],
      value: parseEther(amount), // Converts "1" ETH to 10^18 wei
    });
  };

  if (!isMounted) return null;

  return (
    <div className="min-h-screen bg-black text-white font-mono">
      <header className="border-b border-cyan-500/30 bg-black/90 backdrop-blur-xl sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-6 py-5 flex justify-between items-center">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 bg-gradient-to-br from-cyan-400 via-purple-500 to-pink-500 rounded-2xl flex items-center justify-center text-2xl shadow-lg shadow-cyan-500/50">🌊</div>
            <h1 className="text-4xl font-bold tracking-tighter bg-gradient-to-r from-cyan-400 via-purple-500 to-pink-500 bg-clip-text text-transparent">
              NEXUS<span className="text-cyan-400">STREAM</span>
            </h1>
          </div>
          <div><ConnectButton /></div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-6 py-12">
        <div className="text-center mb-16">
          <h2 className="text-6xl font-bold tracking-tighter mb-6">
            Funds That <span className="text-transparent bg-clip-text bg-gradient-to-r from-cyan-400 to-purple-500">Stream Live</span>
          </h2>
          <p className="text-xl text-gray-400 max-w-2xl mx-auto">Milestone-locked freelance escrow on Sepolia Testnet</p>
        </div>

        <div className="max-w-2xl mx-auto bg-zinc-950/90 border border-cyan-500/30 rounded-3xl p-10 backdrop-blur-2xl">
          <h3 className="text-3xl font-semibold mb-8 text-center text-cyan-400">Create New Payment Stream</h3>
          
          <div className="space-y-8">
            <div>
              <label className="block text-sm text-gray-400 mb-3">Developer Wallet Address</label>
              <input
                type="text"
                value={developerAddress}
                onChange={(e) => setDeveloperAddress(e.target.value)}
                placeholder="0x1234...abcd"
                className="w-full bg-black border border-zinc-700 focus:border-cyan-400 rounded-2xl px-6 py-5 text-lg outline-none"
              />
            </div>

            <div className="grid grid-cols-2 gap-6">
              <div>
                <label className="block text-sm text-gray-400 mb-3">Total Amount (ETH)</label>
                <input
                  type="number"
                  value={amount}
                  onChange={(e) => setAmount(e.target.value)}
                  placeholder="0.01"
                  className="w-full bg-black border border-zinc-700 focus:border-cyan-400 rounded-2xl px-6 py-5 text-lg outline-none"
                />
              </div>
              <div>
                <label className="block text-sm text-gray-400 mb-3">Duration (Days)</label>
                <input
                  type="number"
                  value={durationDays}
                  onChange={(e) => setDurationDays(e.target.value)}
                  placeholder="30"
                  className="w-full bg-black border border-zinc-700 focus:border-cyan-400 rounded-2xl px-6 py-5 text-lg outline-none"
                />
              </div>
            </div>

            <button
              onClick={handleCreateStream}
              disabled={isPending || !isConnected}
              className="w-full py-6 text-xl font-semibold rounded-2xl bg-gradient-to-r from-cyan-500 via-purple-600 to-pink-500 hover:brightness-110 disabled:opacity-50 transition-all duration-200"
            >
              {isPending ? "CONFIRM IN WALLET..." : "DEPOSIT & START STREAM"}
            </button>

            {/* Success or Error Messages */}
            {isSuccess && <p className="text-green-400 text-center mt-4">🎉 Transaction Sent Successfully!</p>}
            {error && <p className="text-red-400 text-center mt-4 text-sm max-w-full overflow-hidden text-ellipsis whitespace-nowrap">Error: {error.message}</p>}
          </div>
        </div>
      </main>
    </div>
  );
}

// ==========================================
// 4. MAIN PAGE EXPORT
// ==========================================
export default function NexusStreamDashboard() {
  return (
    <WagmiProvider config={config}>
      <QueryClientProvider client={queryClient}>
        <RainbowKitProvider theme={darkTheme({ accentColor: '#06b6d4', accentColorForeground: 'white', borderRadius: 'large' })}>
          <NexusStreamUI />
        </RainbowKitProvider>
      </QueryClientProvider>
    </WagmiProvider>
  );
}