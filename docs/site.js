'use strict';
function estimate([tb, reduction, extra, price, monthly, migration]) {
  if (![tb,extra,price,monthly,migration].every(x=>Number.isFinite(x) && x>=0) ||
      tb===0 || !Number.isFinite(reduction) || reduction>100) return null;
  const released=tb*reduction/100-extra;
  const net=12*(released*price-monthly)-migration;
  return Number.isFinite(net) ? {released,net} : null;
}
function measured(line){
  let r;
  try { r=JSON.parse(line); } catch { return null; }
  if(!r || r.dry_run!==false || Object.keys(r).length!==4 ||
     ![r.jobs,r.stored_bytes,r.archive_bytes].every(x=>Number.isSafeInteger(x) && x>0)) return null;
  return [r.stored_bytes/1e12,100*(r.stored_bytes-r.archive_bytes)/r.stored_bytes];
}
if (typeof module !== 'undefined') module.exports=Object.assign(estimate,{measured});
if (typeof document !== 'undefined') {
  const zh=document.documentElement.lang==='zh-CN';
  const form=document.querySelector('form');
  if(form){
    const n=new Intl.NumberFormat(zh?'zh-CN':'en-US',{maximumFractionDigits:2});
    function render(){
      const v=estimate(Array.from(form.querySelectorAll('input'),i=>i.valueAsNumber));
      document.getElementById('net').textContent=v?n.format(v.net):'—';
      document.getElementById('released').textContent=v?
        (zh?'可释放容量 ':'Capacity released ')+n.format(v.released)+' TB':
        (zh?'请检查所有输入及百分比范围。':'Check all inputs and the percentage range.');
    }
    const apply=document.getElementById('apply');
    if(apply) apply.onclick=()=>{
      const summary=document.getElementById('summary');
      const data=measured(summary.value);
      const feedback=document.getElementById('feedback');
      summary.value='';
      if(!data){
        feedback.textContent=zh?'无法读取完整汇总，计算值未变。':'Invalid or incomplete summary. Values unchanged.';
        return;
      }
      const fields=form.querySelectorAll('input');
      fields[0].value=data[0];
      fields[1].value=Number(data[1].toFixed(8));
      feedback.textContent=zh?'已填入本批容量及变化比例。请核对单价和额外成本。':'Batch sizes applied. Review the rates and overhead.';
      render();
    };
    form.addEventListener('input',render);
    form.addEventListener('submit',e=>e.preventDefault());
    render();
    document.getElementById('print').onclick=()=>window.print();
    const links=document.querySelectorAll('.notes a');
    if(links.length){
      const note=links[Math.floor(Date.now()/604800000)%links.length];
      const featured=document.getElementById('featured');
      featured.textContent=note.textContent;
      featured.href=note.href;
    }
  }
}
if (typeof document !== 'undefined') {
  const share=document.getElementById('share');
  const status=document.getElementById('status');
  if(!/^https?:$/.test(location.protocol)) share.hidden=true;
  share.onclick=async()=>{
    const url=location.origin+location.pathname;
    status.textContent='';
    try {
      if(navigator.share) await navigator.share({title:document.title,url});
      else {
        await navigator.clipboard.writeText(url);
        status.textContent=document.documentElement.lang==='zh-CN'?'链接已复制':'Link copied';
      }
    } catch(e) {
      if(e.name!=='AbortError') status.textContent=url;
    }
  };
}
if (typeof document !== 'undefined') {
  const copy=document.getElementById('copy');
  const command=document.getElementById('command');
  const estimatePanel=document.getElementById('estimate');
  if(copy && command){
    const zh=document.documentElement.lang==='zh-CN';
    copy.onclick=async()=>{
      try {
        await navigator.clipboard.writeText(command.textContent);
        copy.textContent=zh?'已复制':'Copied';
      } catch {
        const selection=window.getSelection();
        selection.selectAllChildren(command);
        copy.textContent=zh?'已选中，请手动复制':'Selected — copy manually';
      }
    };
  }
  if(estimatePanel){
    const openEstimate=()=>{
      if(location.hash==='#estimate'){
        estimatePanel.open=true;
        estimatePanel.scrollIntoView();
      }
    };
    window.addEventListener('hashchange',openEstimate);
    openEstimate();
  }
}
