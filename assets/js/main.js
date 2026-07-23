(function(){
  var reduce=window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* barra de progresso */
  var prog=document.getElementById('prog');
  function onScroll(){
    var h=document.documentElement;
    var pct=(h.scrollTop||document.body.scrollTop)/((h.scrollHeight-h.clientHeight)||1)*100;
    prog.style.width=Math.min(pct,100)+'%';
  }
  document.addEventListener('scroll',onScroll,{passive:true});onScroll();

  /* contadores */
  function countUp(el){
    var to=parseFloat(el.getAttribute('data-to'))||0;
    var suffix=el.getAttribute('data-suffix')||'';
    var dur=1250,t0=null;
    function fmt(n){return Math.round(n).toLocaleString('pt-PT');}
    if(reduce){el.innerHTML=fmt(to)+suffix;return;}
    function step(ts){
      if(!t0)t0=ts;
      var p=Math.min((ts-t0)/dur,1);
      var e=1-Math.pow(1-p,3);
      el.innerHTML=fmt(to*e)+suffix;
      if(p<1)requestAnimationFrame(step);
    }
    requestAnimationFrame(step);
  }

  var items=document.querySelectorAll('.rv');
  var nums=document.querySelectorAll('.stat b[data-to]');

  if(reduce||!('IntersectionObserver' in window)){
    items.forEach(function(el){el.classList.add('in');});
    document.querySelectorAll('.phase').forEach(function(el){el.classList.add('in');});
    nums.forEach(countUp);
    return;
  }

  var io=new IntersectionObserver(function(entries){
    entries.forEach(function(e){
      if(!e.isIntersecting)return;
      e.target.classList.add('in');
      io.unobserve(e.target);
      e.target.querySelectorAll?e.target.querySelectorAll('b[data-to]').forEach(countUp):0;
    });
  },{threshold:.12,rootMargin:'0px 0px -8% 0px'});
  items.forEach(function(el){io.observe(el);});
})();
