const $ = (id) => document.getElementById(id);
const HELPER = "sudo -n -E /usr/local/bin/astrazen-disk";
let disk;

const status = (text) => { $("status").textContent = text; };
const show = (id) => { for (const s of ["ask", "dual", "next"]) $(s).hidden = s !== id; status(""); };

async function helper(args) {
  const r = await Neutralino.os.execCommand(`${HELPER} ${args}`);
  if (r.exitCode !== 0) throw new Error(r.stdErr.trim().split("\n").pop() || "Something went wrong.");
  return r.stdOut.trim().split("\n").pop();
}

function draw() {
  const pct = Number($("slider").value);
  const gb = (b) => Math.round(b / 1e9);
  const astra = disk.bytes * pct / 100;
  $("win").style.width = `${100 - pct}%`;
  $("astra").style.width = `${pct}%`;
  $("legend").textContent = `Windows: ${gb(disk.bytes - astra)} GB · AstraZen: ${gb(astra)} GB`;
}

async function calamares(mode) {
  status("Opening the installer…");
  try { await helper(`calamares ${mode}`); status("Installer closed."); }
  catch (e) { status(e.message); }
}

$("no").onclick = () => calamares("erase");
$("yes").onclick = async () => {
  status("Checking your disk…");
  try {
    disk = JSON.parse(await helper("info"));
    const s = $("slider");
    s.min = disk.minPct; s.max = disk.maxPct;
    s.value = Math.min(Math.max(40, disk.minPct), disk.maxPct);
    show("dual"); draw();
  } catch (e) { status(e.message); }
};
$("slider").oninput = draw;
$("backup").onchange = () => { $("shrink").disabled = !$("backup").checked; };
document.querySelector(".back").onclick = () => show("ask");
$("shrink").onclick = async () => {
  const pct = Number($("slider").value);
  if (!confirm(`Shrink Windows now and give AstraZen ${pct}%? Don't power off.`)) return;
  $("shrink").disabled = true;
  document.querySelector(".back").disabled = true;
  status("Shrinking Windows. This can take a while. Do not power off.");
  try {
    const parts = JSON.parse(await helper(`shrink ${pct}`));
    show("next");
    $("efi").textContent = parts.efi;
    $("root").textContent = parts.root;
  } catch (e) {
    status(e.message);
    document.querySelector(".back").disabled = false;
  }
};
$("continue").onclick = () => calamares("manual");

Neutralino.init();
Neutralino.events.on("windowClose", () => Neutralino.app.exit());
