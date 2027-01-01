// Exercise the offline gallery's state and embedded assets without a network.
const fs = require('node:fs')
const vm = require('node:vm')
const assert = require('node:assert/strict')
const file = fs.readFileSync(process.argv[2], 'utf8')
const code = file.split('<script>')[1].split('</script>')[0]
const create = () => ({
  style:{}, children:[], focus(){}, matches(){return false},
  setAttribute(k,v){this[k]=v}, replaceChildren(){this.children=[]},
  append(b){this.children.push(b)}
})
const elements = {}
const get = key => (elements[key] ||= create())
const document = {
  querySelector:get, createElement:create,
  addEventListener(k,f){this[k]=f}
}
function Option(name,index){this.text=name;this.value=index}
vm.runInNewContext(code, {document,Option})
const key = k => document.keydown({key:k,target:create(),preventDefault(){}})
const all = new Set()
assert.equal(get('h1').textContent,'Porter')
for(let tab=0;tab<5;tab++){
  get('nav').children[tab].onclick()
  const menu=get('#scene')
  const n=menu.children.length
  for(let j=0;j<n;j++){
    menu.onchange({target:{value:String(j)}})
    assert.equal(get('h1').textContent,menu.children[j].text)
    const modes=get('.modes')
    for(let k=0;k<modes.children.length;k++){
      modes.children[k].onclick()
      const src=get('#art').src
      assert(src.startsWith('data:image/webp;base64,'))
      assert.equal(modes.children[k]['aria-pressed'],'true')
      all.add(src)
      if(tab===4 && k===1){
        assert(!get('#pair').hidden)
        const slide=get('#slide')
        slide.value=31;slide.oninput()
        assert.equal(get('#rule').style.left,'31%')
        assert(get('#old').src!==src)
      } else assert(get('#pair').hidden)
    }
    get('#next').onclick()
    assert.equal(Number(menu.value),(j+1)%n)
    get('#prev').onclick()
    assert.equal(Number(menu.value),j)
  }
}
assert.equal(all.size,93)
get('nav').children[0].onclick()
key('ArrowRight')
assert.equal(get('h1').textContent,'Forester')
key('k')
assert.equal(get('#art').alt,'Forester · Twilight')
console.log('OFFLINE_GALLERY_OK',all.size,'distinct images in five collections, buttons, selector, divider and keyboard')
