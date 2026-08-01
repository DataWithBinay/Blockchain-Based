import { useEffect, useState } from 'react'
import { ethers } from 'ethers'
import Card from '../components/Card'
import { CONTRACT_ADDRESS } from '../contract/config'
import { getBrowserProvider, getContractWithSigner } from '../contract/contract'

const initialState = {
  farmerName: '',
  citizenship: '',
  district: '',
  wallet: '',
  farmerId: '',
  subsidyTitle: '',
  subsidyAmount: '',
  subsidyBudget: '',
  equipmentName: '',
  equipmentStock: '',
  supplier: '',
  applicationId: '',
  equipmentId: '',
  quantity: ''
}

function GovernmentDashboard({ account, isConnected }) {
  const [stats, setStats] = useState({ farmers: '0', equipment: '0', subsidies: '0', applications: '0', distributions: '0' })
  const [form, setForm] = useState(initialState)
  const [loading, setLoading] = useState(false)
  const [status, setStatus] = useState('')
  const [error, setError] = useState('')
  const [roleHint, setRoleHint] = useState('')

  const updateField = (field, value) => setForm((prev) => ({ ...prev, [field]: value }))

  const readStats = async () => {
    try {
      const provider = await getBrowserProvider()
      const contract = new ethers.Contract(CONTRACT_ADDRESS, [
        'function getTotalFarmers() view returns (uint256)',
        'function getTotalEquipment() view returns (uint256)',
        'function getTotalSubsidies() view returns (uint256)',
        'function getTotalApplications() view returns (uint256)',
        'function getTotalDistributions() view returns (uint256)'
      ], provider)

      const [farmers, equipment, subsidies, applications, distributions] = await Promise.all([
        contract.getTotalFarmers(),
        contract.getTotalEquipment(),
        contract.getTotalSubsidies(),
        contract.getTotalApplications(),
        contract.getTotalDistributions()
      ])

      setStats({
        farmers: farmers.toString(),
        equipment: equipment.toString(),
        subsidies: subsidies.toString(),
        applications: applications.toString(),
        distributions: distributions.toString()
      })
    } catch (err) {
      // Error is already handled by the UI state
    }
  }

  useEffect(() => {
    readStats()
  }, [])

  useEffect(() => {
    if (!isConnected || !account) {
      setRoleHint('Connect MetaMask to continue.')
      return
    }

    setRoleHint('Use the deployer/government wallet for these actions.')
  }, [account, isConnected])

  const handleSubmit = async (event, action) => {
    event.preventDefault()
    if (!isConnected) {
      setError('Connect your wallet first.')
      return
    }

    setLoading(true)
    setError('')
    setStatus('Sending transaction...')

    try {
      const contract = await getContractWithSigner()
      let tx
      switch (action) {
        case 'registerFarmer':
          tx = await contract.registerFarmer(form.farmerName, form.citizenship, form.district, form.wallet || account)
          break
        case 'approveFarmer':
          tx = await contract.approveFarmer(form.farmerId)
          break
        case 'createSubsidy':
          tx = await contract.createSubsidy(form.subsidyTitle, form.subsidyAmount, form.subsidyBudget)
          break
        case 'addEquipment':
          tx = await contract.addEquipment(form.equipmentName, form.equipmentStock, form.supplier)
          break
        case 'approveApplication':
          tx = await contract.approveApplication(form.applicationId)
          break
        case 'distributeEquipment':
          tx = await contract.distributeEquipment(form.applicationId, form.equipmentId, form.quantity)
          break
        default:
          throw new Error('Unsupported action')
      }

      setStatus('Transaction sent. Waiting for confirmation...')
      await tx.wait()
      setStatus('Transaction confirmed successfully.')
      setForm(initialState)
      await readStats()
    } catch (err) {
      // Error message is displayed in the UI
      const fallbackMessage = err.shortMessage || err.message || 'Transaction failed'
      const message = fallbackMessage.includes('Only government can perform this action')
        ? 'This wallet is not registered as a government account. Use the contract deployer wallet or ask the owner to add this address as government.'
        : fallbackMessage.includes('Chain ID 31337')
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
          <p className="eyebrow">Government Portal</p>
          <h2>Government Dashboard</h2>
        </div>
        <p className="helper-text">Connected account: {account || 'Not connected'} | {roleHint}</p>
      </div>

      <div className="stats-grid">
        <Card title="Farmers" value={stats.farmers} subtitle="Registered farmers" />
        <Card title="Equipment" value={stats.equipment} subtitle="Available inventory" />
        <Card title="Subsidies" value={stats.subsidies} subtitle="Active subsidy programs" />
        <Card title="Applications" value={stats.applications} subtitle="Farmer requests" />
        <Card title="Distributions" value={stats.distributions} subtitle="Delivered equipment" />
      </div>

      <div className="forms-grid">
        <form className="panel" onSubmit={(event) => handleSubmit(event, 'registerFarmer')}>
          <h3>Register Farmer</h3>
          <input placeholder="Farmer Name" value={form.farmerName} onChange={(event) => updateField('farmerName', event.target.value)} />
          <input placeholder="Citizenship Number" value={form.citizenship} onChange={(event) => updateField('citizenship', event.target.value)} />
          <input placeholder="District" value={form.district} onChange={(event) => updateField('district', event.target.value)} />
          <input placeholder="Wallet Address" value={form.wallet} onChange={(event) => updateField('wallet', event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Register Farmer'}</button>
        </form>

        <form className="panel" onSubmit={(event) => handleSubmit(event, 'approveFarmer')}>
          <h3>Approve Farmer</h3>
          <input placeholder="Farmer ID" value={form.farmerId} onChange={(event) => updateField('farmerId', event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Approve'}</button>
        </form>

        <form className="panel" onSubmit={(event) => handleSubmit(event, 'createSubsidy')}>
          <h3>Create Subsidy</h3>
          <input placeholder="Title" value={form.subsidyTitle} onChange={(event) => updateField('subsidyTitle', event.target.value)} />
          <input placeholder="Amount" value={form.subsidyAmount} onChange={(event) => updateField('subsidyAmount', event.target.value)} />
          <input placeholder="Budget" value={form.subsidyBudget} onChange={(event) => updateField('subsidyBudget', event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Create Subsidy'}</button>
        </form>

        <form className="panel" onSubmit={(event) => handleSubmit(event, 'addEquipment')}>
          <h3>Add Equipment</h3>
          <input placeholder="Equipment Name" value={form.equipmentName} onChange={(event) => updateField('equipmentName', event.target.value)} />
          <input placeholder="Stock" value={form.equipmentStock} onChange={(event) => updateField('equipmentStock', event.target.value)} />
          <input placeholder="Supplier Address" value={form.supplier} onChange={(event) => updateField('supplier', event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Add Equipment'}</button>
        </form>

        <form className="panel" onSubmit={(event) => handleSubmit(event, 'approveApplication')}>
          <h3>Approve Application</h3>
          <input placeholder="Application ID" value={form.applicationId} onChange={(event) => updateField('applicationId', event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Approve Application'}</button>
        </form>

        <form className="panel" onSubmit={(event) => handleSubmit(event, 'distributeEquipment')}>
          <h3>Distribute Equipment</h3>
          <input placeholder="Application ID" value={form.applicationId} onChange={(event) => updateField('applicationId', event.target.value)} />
          <input placeholder="Equipment ID" value={form.equipmentId} onChange={(event) => updateField('equipmentId', event.target.value)} />
          <input placeholder="Quantity" value={form.quantity} onChange={(event) => updateField('quantity', event.target.value)} />
          <button type="submit" className="button primary" disabled={loading}>{loading ? 'Processing...' : 'Distribute Equipment'}</button>
        </form>
      </div>

      {(status || error) ? (
        <div className={`message-box ${error ? 'error' : 'success'}`}>
          {error || status}
        </div>
      ) : null}
    </div>
  )
}

export default GovernmentDashboard
