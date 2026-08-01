import { useEffect, useState } from 'react'
import { ethers } from 'ethers'
import { CONTRACT_ADDRESS } from '../contract/config'
import { getBrowserProvider, getContractWithSigner } from '../contract/contract'

function FarmerDashboard({ account, isConnected }) {
  const [subsidyId, setSubsidyId] = useState('')
  const [status, setStatus] = useState('')
  const [error, setError] = useState('')
  const [application, setApplication] = useState(null)
  const [distribution, setDistribution] = useState(null)
  const [loading, setLoading] = useState(false)
  const [roleHint, setRoleHint] = useState('')

  const loadFarmerData = async () => {
    if (!isConnected || !account) return

    try {
      const provider = await getBrowserProvider()
      const contract = new ethers.Contract(CONTRACT_ADDRESS, [
        'function farmerIdByWallet(address) view returns (uint256)',
        'function getFarmerApplications(uint256) view returns (uint256[])',
        'function getFarmerDistributions(uint256) view returns (uint256[])',
        'function getApplication(uint256) view returns ((uint256,uint256,uint256,uint256,uint8,bool))',
        'function getDistribution(uint256) view returns ((uint256,uint256,uint256,uint256,uint256))',
        'function getFarmer(uint256) view returns ((uint256,string,bytes32,string,bool,bool,uint256,uint256,address,bool))'
      ], provider)

      const farmerId = await contract.farmerIdByWallet(account)
      if (farmerId.toString() === '0') {
        setApplication(null)
        setDistribution(null)
        return
      }

      const appIds = await contract.getFarmerApplications(farmerId)
      if (appIds.length > 0) {
        const latestApplication = await contract.getApplication(appIds[appIds.length - 1])
        const statusValue = latestApplication[4] === 1 ? 'Approved' : latestApplication[4] === 2 ? 'Rejected' : 'Pending'
        setApplication({ id: latestApplication[0].toString(), status: statusValue, subsidyId: latestApplication[2].toString() })
      } else {
        setApplication(null)
      }

      const distIds = await contract.getFarmerDistributions(farmerId)
      if (distIds.length > 0) {
        const latestDistribution = await contract.getDistribution(distIds[distIds.length - 1])
        setDistribution({ id: latestDistribution[0].toString(), equipmentId: latestDistribution[2].toString(), quantity: latestDistribution[3].toString() })
      } else {
        setDistribution(null)
      }
    } catch (err) {
      // Error is already handled by the UI state
    }
  }

  useEffect(() => {
    if (!isConnected || !account) {
      setRoleHint('Connect MetaMask to continue.')
      return
    }

    setRoleHint('This wallet will be treated as the farmer for the demo.')
    loadFarmerData()
  }, [account, isConnected])

  const handleApply = async (event) => {
    event.preventDefault()
    if (!isConnected) {
      setError('Connect your wallet first.')
      return
    }

    setLoading(true)
    setError('')
    setStatus('Submitting subsidy application...')

    try {
      const contract = await getContractWithSigner()
      const tx = await contract.applyForSubsidy(subsidyId)
      setStatus('Transaction sent. Waiting for confirmation...')
      await tx.wait()
      setStatus('Application submitted successfully.')
      await loadFarmerData()
    } catch (err) {
      // Error message is displayed in the UI
      const fallbackMessage = err.shortMessage || err.message || 'Application failed'
      const message = fallbackMessage.includes('Chain ID 31337')
        ? 'Switch MetaMask to the local Anvil network (Chain ID 31337).'
        : fallbackMessage
      setError(message)
      setStatus('')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="dashboard-page">
      <div className="section-heading">
        <div>
          <p className="eyebrow">Farmer Portal</p>
          <h2>Farmer Dashboard</h2>
        </div>
        <p className="helper-text">Connected wallet: {account || 'Not connected'} | {roleHint}</p>
      </div>

      <div className="panel large-panel">
        <form onSubmit={handleApply}>
          <h3>Apply for Subsidy</h3>
          <input placeholder="Subsidy ID" value={subsidyId} onChange={(event) => setSubsidyId(event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Apply Subsidy'}</button>
        </form>
      </div>

      <div className="info-grid">
        <div className="panel">
          <h3>Application Status</h3>
          {application ? (
            <div>
              <p><strong>Application ID:</strong> {application.id}</p>
              <p><strong>Subsidy ID:</strong> {application.subsidyId}</p>
              <p><strong>Status:</strong> {application.status}</p>
            </div>
          ) : (
            <p>No application found yet.</p>
          )}
        </div>

        <div className="panel">
          <h3>Distributed Equipment</h3>
          {distribution ? (
            <div>
              <p><strong>Distribution ID:</strong> {distribution.id}</p>
              <p><strong>Equipment ID:</strong> {distribution.equipmentId}</p>
              <p><strong>Quantity:</strong> {distribution.quantity}</p>
            </div>
          ) : (
            <p>No distributions recorded yet.</p>
          )}
        </div>
      </div>

      {(status || error) ? (
        <div className={`message-box ${error ? 'error' : 'success'}`}>
          {error || status}
        </div>
      ) : null}
    </div>
  )
}

export default FarmerDashboard
