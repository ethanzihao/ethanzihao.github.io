const prose = document.querySelector('.prose')
const toc = document.querySelector('#toc')
for (const heading of prose.querySelectorAll('h2,h3,h4')) {
  heading.id ||= 'section-'+toc.children.length
  const li = document.createElement('li')
  const a = document.createElement('a')
  a.href = '#'+heading.id
  a.textContent = heading.textContent
  li.style.marginLeft = (Number(heading.tagName[1])-2)+'em'
  li.append(a)
  toc.append(li)
}
toc.parentElement.hidden = !toc.children.length
for (const pre of prose.querySelectorAll('pre')) {
  const copy = document.createElement('button')
  copy.textContent = 'Copy code'
  pre.before(copy)
  copy.onclick = async () => {
    try {
      await navigator.clipboard.writeText(pre.innerText)
      copy.textContent = 'Copied'
    } catch { copy.textContent = 'Select and copy manually' }
    setTimeout(()=>copy.textContent='Copy code',2000)
  }
}
renderMathInElement(prose,{delimiters:[
  {left:'$$',right:'$$',display:true},
  {left:'$',right:'$',display:false}
],throwOnError:false, trust:false})
