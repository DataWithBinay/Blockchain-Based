import { ethers } from 'ethers'
import abi from './abi.json'
import { CONTRACT_ADDRESS } from './config'

export async function getBrowserProvider() {
  if (!window.ethereum) {
    throw new Error('MetaMask is not installed. Please install it to continue.')
  }

  const provider = new ethers.BrowserProvider(window.ethereum)
  const network = await provider.getNetwork()

  if (Number(network.chainId) !== 31337) {
    throw new Error('Switch MetaMask to the local Anvil network (Chain ID 31337).')
  }

  return provider
}

export async function getContractWithSigner() {
  const provider = await getBrowserProvider()
  const signer = await provider.getSigner()
  const contract = new ethers.Contract(CONTRACT_ADDRESS, abi, signer)

  if (!contract.runner) {
    throw new Error('Unable to create a contract instance. Check the contract address and network.')
  }

  return contract
}
