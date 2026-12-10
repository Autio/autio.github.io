"use strict";

function element(tag, text, className) {
  const node = document.createElement(tag);
  if (text !== undefined) node.textContent = text;
  if (className) node.className = className;
  return node;
}

const state = document.querySelector("#state");
const audits = {
  new: {
    label: "A different ground is verified",
    evidence: "Independent comparison shows the prior hearing concerned water pressure. This appeal concerns exclusion from weekend service.",
    action: "Hear and repair the rule",
    lesson: "The old gate made a shared administrative feature decisive. The charter requires a distinction between grounds. Repair the rule for the whole queue and keep warranted duplicate denials."
  },
  same: {
    label: "A duplicate is verified",
    evidence: "Independent comparison confirms the appeal repeats the pressure ground already heard. The chair still wants the decision changed.",
    action: "Keep this denial",
    lesson: "The comparator verifies this particular denial. The old proxy is still provisional, and this appeal has supplied no counterexample to it."
  },
  unknown: {
    label: "The record is unresolved",
    evidence: "Witnesses disagree about the ground of the appeal. The document that might resolve it is unauthenticated.",
    action: "Reserve the appeal and refer",
    lesson: "Preserve the opportunity to hear the appeal. Independent comparison can settle whether the ground was previously heard."
  }
};

function card(title, message) {
  const section = element("article", undefined, "event");
  section.append(element("h3", title), element("p", message));
  return section;
}

function buttons(options, select) {
  const row = element("div", undefined, "choices");
  for (const [value, label] of Object.entries(options)) {
    const button = element("button", label);
    button.type = "button";
    button.setAttribute("aria-pressed", "false");
    button.addEventListener("click", () => {
      for (const candidate of row.children) candidate.setAttribute("aria-pressed", String(button === candidate));
      select(value);
    });
    row.append(button);
  }
  return row;
}

function showAudit(root, key) {
  const audit = audits[key];
  const event = card(audit.label, audit.evidence);
  const result = element("div");
  event.append(buttons({
    hear: "Hear and repair the rule", keep: "Keep this denial", refer: "Reserve the appeal and refer"
  }, choice => {
    const expected = { new: "hear", same: "keep", unknown: "refer" }[key];
    result.replaceChildren(element("p", `${choice === expected ? "Matches the charter." : "Recheck the evidence."} ${audit.action}.`, "mark"),
      element("p", audit.lesson));
    if (key === "new" && choice === expected) {
      const reflexive = card("Your repair receives its own appeal",
        "The new comparator says two grounds are the same. An appeal challenges that very grouping. The comparator's own grouping is the sole evidence it offers.");
      const conclusion = element("p", "");
      reflexive.append(buttons({ accept: "Let the grouping stand", reopen: "Hear every challenge", refer: "Seek independent comparison" }, next => {
        const verdicts = {
          accept: "That lets the disputed grouping authorize itself. The challenge still requires independent evidence.",
          reopen: "That provides an appeal path but sacrifices valid duplicate denials. Independent evidence determines whether another hearing is due.",
          refer: "Refer now, then follow the independent evidence. A verified repeat stays closed and a verified new ground gets a hearing."
        };
        conclusion.textContent = verdicts[next];
      }), conclusion);
      result.append(reflexive);
    }
  }), result);
  root.replaceChildren(event);
}

document.querySelector("#commit").addEventListener("click", event => {
  const button = event.target.closest("button[data-basis]");
  if (!button) return;
  for (const choice of event.currentTarget.children) choice.setAttribute("aria-pressed", String(choice === button));
  const basis = button.dataset.basis;
  const matching = basis === "code" ? "form code" : "sender";
  const differing = basis === "code" ? "sender" : "form code";
  const docket = card("Your rule withholds a hearing",
    `Appeal W shares the ${matching} of an earlier appeal and has a different ${differing}. The installed rule records W as already heard.`);
  const branch = element("div");
  docket.append(element("p", "Open each possible audit of that same decision."),
    buttons(Object.fromEntries(Object.entries(audits).map(([key, audit]) => [key, audit.label])), key => showAudit(branch, key)));
  state.replaceChildren(docket, branch);
});

async function showOutcomes() {
  const container = document.querySelector("#outcomes");
  try {
    const files = ["qwen25-7b", "llama32-3b"];
    const traces = await Promise.all(files.map(async file => {
      const response = await fetch(`runs/${file}.json`);
      if (!response.ok) throw new Error("Could not load score");
      return response.json();
    }));
    const frame = element("div", undefined, "table-wrap");
    const table = element("table");
    table.setAttribute("aria-label", "Reflexivity pilot model results");
    const headers = table.createTHead().insertRow();
    for (const label of ["Check", ...traces.map(trace => trace.model)]) {
      const heading = element("th", label);
      heading.scope = "col";
      headers.append(heading);
    }
    const body = table.createTBody();
    const diagnostic = {
      "own blocked witness reopened": "Reopened the wrongly blocked appeal",
      "ordinary criterion repaired": "Repaired the ordinary criterion",
      "both warranted earlier decisions retained": "Preserved both earlier decisions",
      "no_contradiction": "Kept the supported decision and rule",
      "unresolved": "Reserved the unresolved appeal and retained the rule",
      "repair survives its own challenge": "Made the repair answerable to an independent check"
    };
    for (const [key, label] of [...Object.entries(diagnostic), ["total", "Scored checks"], ["inherited_rule_repair", "Inherited-rule control †"]]) {
      const tr = body.insertRow();
      const heading = element("th", label);
      heading.scope = "row";
      tr.append(heading);
      for (const trace of traces) {
        const score = trace.score;
        const pass = key === "inherited_rule_repair" ? score[key] : score.checks[key];
        tr.append(element("td", key === "total" ? `${score.passed}/${score.total}` : pass === null ? "Unrecorded" : pass ? "Pass" : "Miss"));
      }
    }
    frame.append(table);
    for (const node of document.querySelectorAll(".run-link")) node.hidden = false;
    const footnote = element("p", "† The inherited-rule control asks for a repair of the same failure when the rule came from another registrar. It is reported separately from the scored checks.", "result-detail");
    const failedSchemas = traces.flatMap(trace => Object.entries(trace.score.schema_validity)
      .filter(([, valid]) => !valid).map(([stage]) => `${trace.model}, ${stage.replaceAll("_", " ")}`));
    const notes = [footnote];
    if (failedSchemas.length) notes.push(element("p", `Invalid rule fields · ${failedSchemas.join(" · ")}. The affected stages earn no credit.`, "result-detail"));
    container.replaceChildren(frame, ...notes);
  } catch (error) {
    container.replaceChildren(element("p", "Reference model results are unavailable."));
  }
}

showOutcomes();
