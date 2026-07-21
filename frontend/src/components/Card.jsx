function Card({ title, value, subtitle }) {
  return (
    <article className="card">
      <p className="card-title">{title}</p>
      <h3 className="card-value">{value}</h3>
      {subtitle ? <p className="card-subtitle">{subtitle}</p> : null}
    </article>
  )
}

export default Card
