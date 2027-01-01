async function archive() {
  const form = document.querySelector('#filters')
  const status = document.querySelector('#status')
  const results = document.querySelector('#results')
  const pages = document.querySelector('#pages')
  const kind = location.pathname.split('/')[1]
  const rows = await (await fetch('index.json')).json()
  const size = kind === 'updates' ? 30 : 12
  if (!rows.length) {
    status.textContent = 'No ' + kind + ' yet.'
    return
  }
  for (const row of rows) {
    row.year = row.date.slice(0,4)
    row.month = row.date.slice(5,7)
    row.tag = row.tags || []
    row.text = row.text.toLowerCase()
  }
  for (const select of form.querySelectorAll('select')) {
    const key = select.name
    const values = [...new Set(rows.flatMap(row => row[key]).filter(Boolean))].sort()
    if (key === 'year') values.reverse()
    select.add(new Option('All', ''))
    for (const value of values) {
      const label = key === 'month' ? new Date(2000, value-1, 1).toLocaleString('en',{month:'long'}) : value
      select.add(new Option(label, value))
    }
  }
  form.hidden = false
  function render() {
    const params = new URLSearchParams(location.search)
    for (const field of form.querySelectorAll('[name]')) field.value = params.get(field.name) || ''
    const filters = [...new FormData(form)].filter(([,v]) => v)
    const matches = rows.filter(row => filters.every(([key,value]) => {
      switch (key) {
        case 'q': return row.text.includes(value.trim().toLowerCase())
        case 'tag': return row.tag.includes(value)
        case 'from': return row.date >= value
        case 'to': return row.date <= value
        default: return row[key] === value
      }
    }))
    const total = Math.ceil(matches.length / size)
    const id = location.hash.slice(1)
    const index = id ? matches.findIndex(row => row.id === id) : -1
    const page = index >= 0 ? Math.floor(index/size)+1 :
      Math.max(1,Math.min(total,parseInt(params.get('page'),10)||1))
    status.textContent = id && index < 0 ? 'Update not found.' :
      total ? matches.length + (matches.length === 1 ? ' result' : ' results') : 'No matching ' + kind + '.'
    results.innerHTML = matches.slice((page-1)*size,page*size).map(row => row.html).join('')
    pages.replaceChildren()
    function link(label,n) {
      const a = document.createElement('a')
      params.set('page',n)
      a.href = '?' + params
      a.textContent = label
      pages.append(a)
    }
    if (page > 1) link('← Previous',page-1)
    if (total > 1) pages.append('Page '+page+' of '+total)
    if (page < total) link('Next →',page+1)
    if (index >= 0) document.getElementById(id).scrollIntoView({block:'center'})
  }
  function navigate(params) {
    history.pushState(null,'',location.pathname+(params.size?'?'+params:''))
    render()
  }
  let timer
  form.oninput = event => {
    clearTimeout(timer)
    const params = new URLSearchParams([...new FormData(form)].filter(([,v]) => v))
    if (event.target.name === 'q') timer = setTimeout(()=>navigate(params),250)
    else navigate(params)
  }
  form.onsubmit = event => event.preventDefault()
  form.onreset = event => {event.preventDefault(); clearTimeout(timer); navigate(new URLSearchParams())}
  window.onpopstate = () => {clearTimeout(timer); render()}
  render()
}
archive().catch(()=>document.querySelector('#status').textContent='Unable to load entries. Please reload.')
