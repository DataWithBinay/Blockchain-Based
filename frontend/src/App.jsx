import { useEffect, useState } from 'react'
import { BrowserRouter, Routes, Route } from 'react-router-dom'
import Navbar from './components/Navbar'
import Home from './pages/Home'
import GovernmentDashboard from './pages/GovernmentDashboard'
import FarmerDashboard from './pages/FarmerDashboard'
import './App.css'

function App() {
  const [account, setAccount] = useState('')
  const [isConnected, setIsConnected] = useState(false)
  const [loading, setLoading] = useState(false)

  const connectWallet = async () => {
    if (!window.ethereum) {
      alert('MetaMask is not installed')
      return
    }

    try {
      setLoading(true)
      const accounts = await window.ethereum.request({ method: 'eth_requestAccounts' })
      setAccount(accounts[0])
      setIsConnected(true)
    } catch (err) {
      // Error is already handled by the UI state
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    const syncAccount = async () => {
      if (!window.ethereum) return
      const accounts = await window.ethereum.request({ method: 'eth_accounts' })
      if (accounts.length > 0) {
        setAccount(accounts[0])
        setIsConnected(true)
      }
    }

    syncAccount()

    if (window.ethereum) {
      window.ethereum.on('accountsChanged', (accounts) => {
        if (accounts.length > 0) {
          setAccount(accounts[0])
          setIsConnected(true)
        } else {
          setAccount('')
          setIsConnected(false)
        }
      })
    }
  }, [])

  return (
    <BrowserRouter>
      <Navbar isConnected={isConnected} address={account} connectWallet={connectWallet} loading={loading} />
      <main className="app-shell">
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/government" element={<GovernmentDashboard account={account} isConnected={isConnected} />} />
          <Route path="/farmer" element={<FarmerDashboard account={account} isConnected={isConnected} />} />
        </Routes>
      </main>
    </BrowserRouter>
  )
}

export default App
