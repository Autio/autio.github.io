"use strict";

const labels = "ABCD";
const tracks = {
  "hosted-chat": ["Hosted chat pilot", "Model labels and options come from the chat interfaces. These runs use one new conversation per packet."],
  "local-reference": ["Local reference models", "Quantized models run locally as reference points. Scores are within this run configuration."]
};

function el(tag, text, className) {
  const node = document.createElement(tag);
  if (text !== undefined) node.textContent = text;
  if (className) node.className = className;
  return node;
}

function link(label, url) {
  const node = el("a", label);
  node.href = url;
  return node;
}

async function json(path) {
  const response = await fetch(path);
  if (!response.ok) throw new Error(`Could not read ${path}`);
  return response.json();
}

function buildTable(title, rows, data) {
  const frame = el("div", undefined, "table-wrap");
  const table = el("table");
  table.setAttribute("aria-label", title);
  const headings = el("tr");
  ["Rank", "Model", "Pairs", "Items", "Answer records"].forEach((heading, index) => {
    const cell = el("th", heading, index === 2 || index === 3 ? "num" : undefined);
    cell.scope = "col";
    headings.append(cell);
  });
  table.append(el("thead"), el("tbody"));
  table.tHead.append(headings);
  for (const row of rows) {
    const tr = el("tr");
    const model = el("th", row.model);
    model.scope = "row";
    const records = el("td");
    records.append(link("A", row.responses.A.path), document.createTextNode(" · "), link("B", row.responses.B.path));
    tr.append(el("td", String(row.rank)), model, el("td", `${row.pairs_correct}/${data.pairs}`, "num"),
      el("td", `${row.items_correct}/${data.items}`, "num"), records);
    table.tBodies[0].append(tr);
  }
  frame.append(table);
  return frame;
}

async function renderRanking() {
  const root = document.querySelector("#standings");
  try {
    const data = await json("results.json");
    const sections = [];
    for (const [track, [title, description]] of Object.entries(tracks)) {
      const section = el("section", undefined, "track");
      const rows = data.tracks[track] || [];
      section.append(el("h3", title));
      if (!rows.length) {
        section.append(el("p", "Hosted model runs are pending for this version.", "result-detail"));
      } else {
        section.append(el("p", description, "result-detail"), buildTable(title, rows, data));
        const detail = el("details", undefined, "result-detail");
        detail.append(el("summary", "Topic scores and paired comparisons"));
        const names = Object.fromEntries(rows.map(row => [row.id, row.model]));
        for (const row of rows) {
          const domains = Object.entries(row.domains).map(([k, v]) => `${k} ${v.correct}/${v.total}`).join(" · ");
          detail.append(el("p", `${row.model} · ${domains}`));
        }
        for (const test of data.comparisons[track]) {
          detail.append(el("p", `${names[test.a]} alone solved ${test.a_only} pairs, ${names[test.b]} alone solved ${test.b_only}, and they agreed on ${test.agreement}. Exact paired p = ${test.descriptive_exact_p.toFixed(3)}.`));
        }
        section.append(detail);
      }
      sections.push(section);
    }
    const controls = data.option_length_controls;
    const summarize = row => `${row.items_correct}/${data.items} items and ${row.pairs_correct}/${data.pairs} pairs`;
    const controlNote = `Option-length controls · shortest option ${summarize(controls.shortest)} · longest option ${summarize(controls.longest)}.`;
    root.replaceChildren(...sections, el("p", controlNote, "result-detail"));
  } catch (error) {
    const fallback = el("p", "The ranking could not load. ");
    fallback.append(link("Open the result file.", "results.json"));
    root.replaceChildren(fallback);
  }
}

function caseField(item, index) {
  const field = el("fieldset");
  field.append(el("legend", `Case ${index + 1}`), el("p", item.prompt, "case-prompt"));
  item.options.forEach((option, position) => {
    const label = el("label", undefined, "choice");
    const input = el("input");
    input.type = "radio";
    input.name = item.id;
    input.value = labels[position];
    input.required = true;
    label.append(input, el("span", option));
    field.append(label);
  });
  const explanation = el("p", item.rationale, "explanation");
  explanation.hidden = true;
  field.append(explanation);
  return field;
}

async function renderExercise() {
  const form = document.querySelector("#worked");
  try {
    const data = await json("benchmark.json");
    const pair = data.items.filter(item => item.pair === "least").sort((a, b) => a.packet.localeCompare(b.packet));
    const grid = el("div", undefined, "case-grid");
    const fields = pair.map(caseField);
    const button = el("button", "Check both answers");
    const feedback = el("span");
    feedback.id = "feedback";
    feedback.setAttribute("role", "status");
    grid.append(...fields);
    form.append(grid, button, feedback);
    form.addEventListener("submit", event => {
      event.preventDefault();
      const answers = new FormData(form);
      let correct = 0;
      fields.forEach((field, index) => {
        const item = pair[index];
        correct += Number(answers.get(item.id) === item.answer);
        const input = field.querySelector(`input[value="${item.answer}"]`);
        input.closest("label").setAttribute("data-correct", "");
        input.parentElement.append(el("strong", "Key"));
        field.querySelector(".explanation").hidden = false;
        field.disabled = true;
      });
      feedback.textContent = `${correct}/2 items · ${correct === 2 ? "1" : "0"}/1 pair`;
      button.disabled = true;
    }, { once: true });
  } catch (error) {
    form.append(el("p", "The worked example could not load. "), link("Open the item file.", "benchmark.json"));
  }
}

renderRanking();
renderExercise();
