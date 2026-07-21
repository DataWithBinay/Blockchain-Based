import { Link } from 'react-router-dom'

function Home() {
  return (
    <section className="hero-section">
      <div className="hero-card">
        <p className="eyebrow">Transparent • Traceable • Efficient</p>
        <h1>Blockchain Agricultural Subsidy Management System</h1>
        <p className="hero-copy">
          A transparent blockchain-based platform for managing agricultural subsidies, farmer approvals, and equipment distribution.
        </p>
        <div className="hero-actions">
          <Link to="/government" className="button primary">
            Open Government Dashboard
          </Link>
          <Link to="/farmer" className="button secondary">
            Go to Farmer Dashboard
          </Link>
        </div>
      </div>
    </section>
  )
}

export default Home
