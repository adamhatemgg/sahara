const moods = {
  happy: {name:"Happy",face:"(^_^)",icon:"☻",message:"I'm feeling great today! Nothing is burning."},
  tired: {name:"Tired",face:"(-_-)z",icon:"☹",message:"Whew... my CPU is working too hard."},
  hungry: {name:"Hungry",face:"(o_o)~",icon:"◉",message:"Could you make some room on the disk?"},
  feverish: {name:"Feverish",face:"(>_<)",icon:"♨",message:"I'm overheating! Things are getting hot."},
  scared: {name:"Scared",face:"(O_O)!",icon:"!",message:"I spotted something suspicious. Help!"},
  worried: {name:"Worried",face:"(._.)?",icon:"?",message:"The recent trend doesn't look very good..."},
  sleeping: {name:"Sleeping",face:"(u_u)",icon:"☾",message:"All quiet. I'm taking a little nap."}
};

function updatePet(mood) {
  const data = moods[mood] || moods.happy;
  document.getElementById("mood").textContent = data.name;
  document.getElementById("face").textContent = data.face;
  document.getElementById("moodIcon").textContent = data.icon;
  document.getElementById("message").textContent = data.message;
  const wrap = document.getElementById("camelWrap");
  wrap.className = `camel-wrap ${mood}`;
}

function updateStats(cpu, memory, disk) {
  [["cpu",cpu],["memory",memory],["disk",disk]].forEach(([id,value]) => {
    const safe = Math.max(0, Math.min(100, Number(value) || 0));
    document.getElementById(id).innerHTML = `${Math.round(safe)}<small>%</small>`;
    document.getElementById(`${id}Bar`).style.width = `${safe}%`;
  });
}

function drawChart() {
  const canvas = document.getElementById("historyChart");
  const rect = canvas.getBoundingClientRect();
  const dpr = window.devicePixelRatio || 1;
  canvas.width = Math.max(1, rect.width * dpr);
  canvas.height = Math.max(1, rect.height * dpr);
  const ctx = canvas.getContext("2d");
  ctx.scale(dpr,dpr);
  const w=rect.width,h=rect.height,left=38,right=8,top=8,bottom=24;
  const cw=w-left-right,ch=h-top-bottom;
  ctx.font="11px Nunito"; ctx.fillStyle="#d5bda2"; ctx.strokeStyle="#674533"; ctx.lineWidth=1;
  for(let p=0;p<=100;p+=25){
    const y=top+ch-(p/100)*ch;
    ctx.beginPath();ctx.moveTo(left,y);ctx.lineTo(w-right,y);ctx.stroke();
    ctx.fillText(`${p}%`,2,y+4);
  }
  const series=[
    {color:"#60ca7b",values:[32,25,31,28,40,60,49,42,46,35,40,30,34,23,37,31,24,35,61,45,38,42,34,39,36]},
    {color:"#59aef2",values:[38,37,42,48,50,52,54,51,55,48,52,49,50,47,51,53,48,52,50,55,57,53,51,56,58]},
    {color:"#ff922e",values:[65,66,70,72,75,76,73,71,74,72,73,70,71,75,72,76,74,77,78,75,73,77,79,78,80]}
  ];
  series.forEach(s=>{
    ctx.beginPath();ctx.strokeStyle=s.color;ctx.lineWidth=3;ctx.lineJoin="round";ctx.lineCap="round";
    s.values.forEach((v,i)=>{const x=left+(i/(s.values.length-1))*cw;const y=top+ch-(v/100)*ch;if(i===0)ctx.moveTo(x,y);else ctx.lineTo(x,y)});
    ctx.stroke();
  });
  ctx.fillStyle="#d5bda2";ctx.font="11px Nunito";
  ["14:10","14:20","14:30","14:40","14:50","15:00"].forEach((t,i)=>ctx.fillText(t,left+(i/5)*cw-12,h-5));
}
document.querySelectorAll(".range-buttons button").forEach(button=>{
  button.addEventListener("click",()=>{
    document.querySelector(".range-buttons .active")?.classList.remove("active");
    button.classList.add("active");
  });
});
window.addEventListener("resize",drawChart);
async function loadStatus() {
  try {
    const res = await fetch("status.json?t=" + Date.now());
    const data = await res.json();
    updateStats(data.cpu, data.memory, data.disk);
    updatePet(data.mood);
  } catch (e) {
    console.log("Waiting for status.json...");
  }
}

loadStatus();
setInterval(loadStatus, 5000);
requestAnimationFrame(drawChart);

// Demo mood controls for development. Remove this helper before final submission if desired.
window.setSahraMood = updatePet;
