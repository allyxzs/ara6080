# City Work & Income Curator (ARA 6080) - Calculator of monthly urban income and spending
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:60800.
# Educational, local-first tool: no accounts, no tracking, and no income or job-search data leaves this device. It does not guarantee a job or income and is not personalized financial advice; figures are your own estimates.
require "http/server"
require "json"

module Ara6080
  VERSION         = "0.1.0"
  PORT            = 60800
  NAME_EN         = "City Work & Income Curator"
  NAME_PT         = "Curador de Trabalho e Renda na Cidade"
  NAME_ES         = "Curador de Trabajo e Ingresos en la Ciudad"
  DEFAULTS        = [3200.0, 1450.0, 260.0, 4.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure core. a = monthly income, b = fixed monthly costs,
  # c = variable spending per week, d = weeks, variant = spending factor (0..4).
  # Returns [left after fixed costs, variable spending in the month,
  #          left at month end, left at month end %].
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    left = a - b - c * d * f
    [a - b, c * d * f, left, a > 0 ? left / a * 100.0 : 0.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64), inputs : Array(Float64) = DEFAULTS) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara6080"
        json.field "name", NAME_EN
        json.field "inputs", inputs
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of "Left at month end" across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[2] }
    max = values.map(&.abs).max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v.abs / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#facc15"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 6080 - Left at month end by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>City Work & Income Curator · ARA 6080</title><style>
:root{--acc:#facc15;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#facc1533,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:grid;grid-template-columns:1.25fr 1fr;gap:18px}header{grid-column:1/-1}.hero{background:linear-gradient(135deg,var(--acc)33,rgba(255,255,255,.05) 55%);border-radius:34px}.big{font-size:clamp(56px,9vw,92px)}.stats{grid-template-columns:repeat(2,1fr)}@media(max-width:860px){.wrap{grid-template-columns:1fr}}
:focus-visible{outline:3px solid var(--acc);outline-offset:3px;border-radius:6px}
.skip{position:absolute;left:-9999px;top:0;background:var(--acc);color:#10131a;padding:12px 20px;border-radius:0 0 14px 0;font-weight:800;z-index:9}
.skip:focus{left:0}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
</style></head><body><a class="skip" href="#tool" data-i18n="skip"></a><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="City Work & Income Curator motif"><rect x="18" y="36" width="84" height="56" rx="14" fill="none" stroke="#facc15" stroke-width="6"/><path d="M18 52 h84" stroke="#facc15" stroke-width="6"/><circle cx="84" cy="74" r="7" fill="#facc15"/><path d="M34 36 a10 10 0 0 1 10-12 h44" fill="none" stroke="#facc15" stroke-width="6" stroke-linecap="round"/></svg></div><span class="pill">ARA 6080 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<main id="tool" style="display:contents"><section class="panel" aria-label="inputs"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="3200.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="1450.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="260.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="4.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big" aria-live="polite">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag" data-i18n="a11y"></p><p class="tag"><strong data-i18n="limits"></strong></p><p><button type="button" id="expbtn" data-i18n="exp"></button> <label style="display:inline-block"><span data-i18n="imp"></span> <input type="file" id="impfile" accept="application/json" style="width:auto"></label></p><p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</main></div><footer>ARA 6080 · City Work & Income Curator · 127.0.0.1:60800</footer>
<script>
var I18N={"en": {"tag": "Calculator of monthly urban income and spending", "name": "City Work & Income Curator", "limits": "Educational, local-first tool: no accounts, no tracking, and no income or job-search data leaves this device. It does not guarantee a job or income and is not personalized financial advice; figures are your own estimates.", "local": "Local-first · no account · income and job data never leave this device", "calc": "Calculate", "variant": "Spending scenario", "result": "Result", "notes": "City notes", "exp": "Export my data (JSON)", "imp": "Import data (JSON)", "skip": "Skip to the tool", "api": "API on this port", "a11y": "This page is an example: measured accent contrast 12.5:1 on the background, full keyboard navigation, visible focus, alt text and reduced-motion support.", "in0": "Monthly income (all sources)", "out0": "Left after fixed costs", "note0": "Separate fixed from variable before judging the month: rent and pass are geography, weekly spending is where choices actually live.", "in1": "Fixed monthly costs (rent, bills, transport pass)", "out1": "Variable spending in the month", "note1": "Run the tight and intensive scenarios before payday, not after — the calculator is a rehearsal, not a verdict.", "in2": "Variable spending per week (food, rides, extras)", "out2": "Left at month end", "note2": "Progress is information, not pressure: a slower week is data for the plan, and real life sets the pace before any deadline.", "in3": "Weeks in the month", "out3": "Left at month end (%)", "note3": "Everything stays on this device: export a local JSON backup you control; nothing about you is sent anywhere.", "var0": "Tight spending", "var1": "Base spending", "var2": "Looser spending", "var3": "Intensive spending", "var4": "Light week spending"}, "pt": {"tag": "Calculadora de renda e gastos do mês urbano", "name": "Curador de Trabalho e Renda na Cidade", "limits": "Ferramenta educativa e local: sem contas, sem rastreamento, e nenhum dado de renda ou de busca de trabalho sai deste aparelho. Não garante emprego nem renda e não é recomendação financeira personalizada; os números são suas próprias estimativas.", "local": "Local e privado · sem conta · dados de renda e trabalho nunca saem deste aparelho", "calc": "Calcular", "variant": "Cenário de gasto", "result": "Resultado", "notes": "Notas da cidade", "exp": "Exportar meus dados (JSON)", "imp": "Importar dados (JSON)", "skip": "Pular para a ferramenta", "api": "API nesta porta", "a11y": "Esta página é exemplo: contraste medido do destaque de 12.5:1 sobre o fundo, navegação completa por teclado, foco visível, textos alternativos e suporte a movimento reduzido.", "in0": "Renda mensal (todas as fontes)", "out0": "Sobra após os custos fixos", "note0": "Separe fixo de variável antes de julgar o mês: aluguel e passe são geografia, o gasto semanal é onde as escolhas moram.", "in1": "Custos fixos do mês (aluguel, contas, passe)", "out1": "Gasto variável no mês", "note1": "Rode os cenários apertado e intensivo antes do pagamento, não depois — a calculadora é ensaio, não veredito.", "in2": "Gasto variável por semana (comida, corridas, extras)", "out2": "Sobra no fim do mês", "note2": "Progresso é informação, não pressão: uma semana mais lenta é dado para o plano, e a vida real dita o ritmo antes de qualquer prazo.", "in3": "Semanas no mês", "out3": "Sobra no fim do mês (%)", "note3": "Tudo fica neste aparelho: exporte um backup JSON local sob seu controle; nada sobre você é enviado a lugar nenhum.", "var0": "Gasto apertado", "var1": "Gasto base", "var2": "Gasto mais solto", "var3": "Gasto intensivo", "var4": "Gasto de semana leve"}, "es": {"tag": "Calculadora de ingresos y gastos del mes urbano", "name": "Curador de Trabajo e Ingresos en la Ciudad", "limits": "Herramienta educativa y local: sin cuentas, sin rastreo, y ningún dato de ingresos o búsqueda de empleo sale de este dispositivo. No garantiza empleo ni ingresos y no es asesoría financiera personalizada; las cifras son tus propias estimaciones.", "local": "Local y privado · sin cuenta · los datos de ingresos y empleo nunca salen de este dispositivo", "calc": "Calcular", "variant": "Escenario de gasto", "result": "Resultado", "notes": "Notas de la ciudad", "exp": "Exportar mis datos (JSON)", "imp": "Importar datos (JSON)", "skip": "Saltar a la herramienta", "api": "API en este puerto", "a11y": "Esta página es un ejemplo: contraste medido del acento de 12.5:1 sobre el fondo, navegación completa por teclado, foco visible, textos alternativos y soporte de movimiento reducido.", "in0": "Ingresos mensuales (todas las fuentes)", "out0": "Queda tras los costos fijos", "note0": "Separa lo fijo de lo variable antes de juzgar el mes: alquiler y pase son geografía, el gasto semanal es donde viven las decisiones.", "in1": "Costos fijos del mes (alquiler, cuentas, pase)", "out1": "Gasto variable en el mes", "note1": "Prueba los escenarios ajustado e intensivo antes del pago, no después — la calculadora es un ensayo, no un veredicto.", "in2": "Gasto variable por semana (comida, viajes, extras)", "out2": "Queda a fin de mes", "note2": "El progreso es información, no presión: una semana más lenta es un dato para el plan, y la vida real marca el ritmo antes que cualquier plazo.", "in3": "Semanas en el mes", "out3": "Queda a fin de mes (%)", "note3": "Todo queda en este dispositivo: exporta una copia JSON local bajo tu control; nada sobre ti se envía a ningún lugar.", "var0": "Gasto ajustado", "var1": "Gasto base", "var2": "Gasto más suelto", "var3": "Gasto intensivo", "var4": "Gasto de semana ligera"}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var left=a-b-c*d*f;return [a-b,c*d*f,left,a>0?left/a*100:0];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara6080-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
document.getElementById('expbtn').addEventListener('click',function(){
var data={agent:'ara6080',lang:document.documentElement.lang,variant:document.getElementById('variant').value,
inputs:[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;})};
var a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(data,null,2)],{type:'application/json'}));
a.download='ara6080-data.json';a.click();URL.revokeObjectURL(a.href);});
document.getElementById('impfile').addEventListener('change',function(ev){
var file=ev.target.files[0];if(!file)return;var rd=new FileReader();
rd.onload=function(){try{var data=JSON.parse(rd.result);
if(data.inputs)data.inputs.forEach(function(v,j){document.getElementById('in'+j).value=v;});
if(data.variant!==undefined)document.getElementById('variant').value=data.variant;
if(data.lang)setLang(data.lang.slice(0,2));run();}catch(e){}};
rd.readAsText(file);});
var saved='en';try{saved=localStorage.getItem('ara6080-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      path = ctx.request.path
      known = ["/", "/api/health", "/api/demo", "/api/calculate"].includes?(path)
      case {ctx.request.method, path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara6080","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          given = [body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f]
          values = calculate(given[0], given[1], given[2], given[3],
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values, given)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.content_type = "application/json"
        if known
          ctx.response.status_code = 405
          ctx.response.print %({"error":"method not allowed"})
        else
          ctx.response.status_code = 404
          ctx.response.print %({"error":"not found"})
        end
      end
    end
    puts "ARA 6080 #{NAME_EN} at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant), nums)
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara6080 #{VERSION}"
    else
      puts "usage: ara6080 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
