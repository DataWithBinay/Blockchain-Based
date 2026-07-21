function WalletConnect({ isConnected, address, connectWallet, loading }) {
  return (
    <div className="wallet-panel">
      {isConnected ? (
        <div className="wallet-chip connected">
          <span className="dot" />
          {address.slice(0, 6)}...{address.slice(-4)}
        </div>
      ) : (
        <button type="button" className="button primary" onClick={connectWallet} disabled={loading}>
          {loading ? 'Connecting...' : 'Connect MetaMask'}
        </button>
      )}
    </div>
  )
}

export default WalletConnect
