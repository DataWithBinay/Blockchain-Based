import { NavLink, Link } from 'react-router-dom'
import WalletConnect from './WalletConnect'

function Navbar({ isConnected, address, connectWallet, loading }) {
  return (
    <nav className="navbar">
      <div className="brand-block">
        <Link to="/" className="brand">
          <span className="brand-icon">🌾</span>
          <span>Subsidy Portal</span>
        </Link>
        <p className="brand-subtitle">Blockchain-based agricultural subsidy management</p>
      </div>

      <div className="nav-links">
        <NavLink to="/" end className={({ isActive }) => (isActive ? 'nav-link active' : 'nav-link')}>
          Home
        </NavLink>
        <NavLink to="/government" className={({ isActive }) => (isActive ? 'nav-link active' : 'nav-link')}>
          Government
        </NavLink>
        <NavLink to="/farmer" className={({ isActive }) => (isActive ? 'nav-link active' : 'nav-link')}>
          Farmer
        </NavLink>
      </div>

      <WalletConnect isConnected={isConnected} address={address} connectWallet={connectWallet} loading={loading} />
    </nav>
  )
}

export default Navbar
