export const GH_GLOBAL_VALUE_FLAGS = new Set(["-R", "--repo", "--hostname"]);
const GRAPHQL_MUTATION_KEYWORD = /\bmutation\b/;
const GH_GRAPHQL_COMMENT_MUTATIONS =
  /\b(addComment|addPullRequestReview|submitPullRequestReview|updatePullRequestReview|deletePullRequestReview|addPullRequestReviewComment|updatePullRequestReviewComment|addPullRequestReviewThread|addPullRequestReviewThreadReply|updateIssueComment|deleteIssueComment|addDiscussionComment|updateDiscussionComment|deleteDiscussionComment)\b/g;
const GH_GRAPHQL_PULL_REQUEST_MUTATIONS =
  /\b(createPullRequest|updatePullRequest|mergePullRequest|enablePullRequestAutoMerge|revertPullRequest)\b/;
const GRAPHQL_CREATE_MUTATION = /^(add|submit)/;
const GRAPHQL_UPDATE_MUTATION = /^update/;
const GRAPHQL_ENDPOINT = /(^|\/)graphql\/?$/;
const GH_API_METHOD_FLAGS = new Set(["-X", "--method"]);
const GH_API_IMPLICIT_POST_FLAGS = new Set([
  "-f",
  "--raw-field",
  "-F",
  "--field",
  "--input",
]);
const GH_API_FLAGS_TAKING_A_VALUE = new Set([
  ...GH_GLOBAL_VALUE_FLAGS,
  ...GH_API_METHOD_FLAGS,
  ...GH_API_IMPLICIT_POST_FLAGS,
  "-H",
  "--header",
  "-p",
  "--preview",
  "-q",
  "--jq",
  "-t",
  "--template",
  "--cache",
]);
const GH_SHORT_FLAGS_TAKING_A_VALUE = new Set([...GH_API_FLAGS_TAKING_A_VALUE].filter((flag) => flag.length === 2));
const GH_CLOSE_SHORT_FLAGS_TAKING_A_VALUE = new Set([...GH_SHORT_FLAGS_TAKING_A_VALUE, "-c"]);
const GH_API_REST_ACTIONS = { POST: "create", PUT: "edit", PATCH: "edit", DELETE: "delete" };
const GH_API_COMMENTS_PATH = /\/(comments|reviews)(\/|\?|#|$)/i;
const GH_API_PULLS_PATH = /\/pulls(\/[^/?#]+)?\/?([?#]|$)/i;
const GH_API_PULL_MERGE_PATH = /\/pulls\/[^/?#]+\/merge\/?([?#]|$)/i;
const GH_API_ISSUE_PATH = /\/issues\/[^/?#]+\/?([?#]|$)/i;
export const GH_BODY_VALUE_FLAGS = ["-b", "--body", "-F", "--body-file"];
const GH_PR_REVIEW_VALUE_FLAGS = [
  "--pr",
  "--thread-id",
  "--review-id",
  "--path",
  "--line",
  "--side",
  "--start-line",
  "--start-side",
  "--event",
  "--commit",
];
const GH_PR_ISSUE_VALUE_FLAGS = [
  "-t",
  "--title",
  "-B",
  "--base",
  "-H",
  "--head",
  "-a",
  "--assignee",
  "-l",
  "--label",
  "-m",
  "--milestone",
  "-r",
  "--reviewer",
  "-p",
  "--project",
  "-T",
  "--template",
  "--add-assignee",
  "--remove-assignee",
  "--add-label",
  "--remove-label",
  "--add-project",
  "--remove-project",
  "--add-reviewer",
  "--remove-reviewer",
  "--reason",
  "--duplicate-of",
  "--subject",
  "-A",
  "--author-email",
  "--match-head-commit",
  "--recover",
];
const GH_BOOLEAN_SHORT_FLAGS_BY_SUBCOMMAND = new Map([
  ["review", new Set(["-a", "-r"])],
  ["merge", new Set(["-m", "-r"])],
]);
export const GH_WRITE_VALUE_FLAGS = new Set([
  ...GH_API_FLAGS_TAKING_A_VALUE,
  ...GH_BODY_VALUE_FLAGS,
  "--reason",
  "--duplicate-of",
  ...GH_PR_REVIEW_VALUE_FLAGS,
]);
const GH_CLOSE_VALUE_FLAGS = new Set([...GH_WRITE_VALUE_FLAGS, "-c", "--comment"]);

export function nonFlagTokensAfterGh(tokens) {
  const result = [];
  for (let index = 1; index < tokens.length; index += 1) {
    const token = tokens[index];
    if (GH_GLOBAL_VALUE_FLAGS.has(token)) {
      index += 1;
      continue;
    }
    if (token.startsWith("-")) continue;
    result.push(token);
  }
  return result;
}

export function isCloseOrReopen(subcommand) {
  return subcommand === "close" || subcommand === "reopen";
}

export function valueFlagsFor(subcommand) {
  return isCloseOrReopen(subcommand) ? GH_CLOSE_VALUE_FLAGS : GH_WRITE_VALUE_FLAGS;
}

export function ghNonBodyValueFlags(subcommand) {
  const flags = [...GH_GLOBAL_VALUE_FLAGS, ...GH_PR_ISSUE_VALUE_FLAGS, ...GH_PR_REVIEW_VALUE_FLAGS];
  const booleanShortFlags = GH_BOOLEAN_SHORT_FLAGS_BY_SUBCOMMAND.get(subcommand);
  return new Set(booleanShortFlags ? flags.filter((flag) => !booleanShortFlags.has(flag)) : flags);
}

export function withAttachedFlagsSplit(tokens) {
  const subcommand = nonFlagTokensAfterGh(tokens)[1];
  const valueFlags = valueFlagsFor(subcommand);
  const shortValueFlags = isCloseOrReopen(subcommand) ? GH_CLOSE_SHORT_FLAGS_TAKING_A_VALUE : GH_SHORT_FLAGS_TAKING_A_VALUE;
  const result = [];
  for (const [index, token] of tokens.entries()) {
    if (valueFlags.has(tokens[index - 1])) {
      result.push(token);
      continue;
    }
    if (token.startsWith("--") && token.includes("=")) {
      const equalsIndex = token.indexOf("=");
      result.push(token.slice(0, equalsIndex), token.slice(equalsIndex + 1));
      continue;
    }
    const shortFlag = token.slice(0, 2);
    if (token.length > 2 && shortValueFlags.has(shortFlag)) {
      const remainder = token.slice(2);
      result.push(shortFlag, remainder.startsWith("=") ? remainder.slice(1) : remainder);
      continue;
    }
    result.push(token);
  }
  return result;
}

const REDIRECTION = /^(?:\d*(?:>>|<>|>\||[<>]&|[<>])|&>>?)/;

export function withoutRedirections(normalized) {
  const subcommand = nonFlagTokensAfterGh(normalized)[1];
  const valueFlags = new Set([...valueFlagsFor(subcommand), ...ghNonBodyValueFlags(subcommand)]);
  const result = [];
  for (let index = 0; index < normalized.length; index += 1) {
    const token = normalized[index];
    const operator = token.match(REDIRECTION);
    if (operator && !valueFlags.has(normalized[index - 1])) {
      if (operator[0] === token) index += 1;
      continue;
    }
    result.push(token);
  }
  return result;
}

export function ghApiArgs(normalized) {
  return normalized.slice(normalized.indexOf("api") + 1);
}

export function ghApiEndpointAndMethod(rest) {
  let endpoint = null;
  let method = null;
  for (let index = 0; index < rest.length; index += 1) {
    const token = rest[index];
    if (GH_API_METHOD_FLAGS.has(token)) {
      method = (rest[index + 1] || "").toUpperCase();
      index += 1;
      continue;
    }
    if (GH_API_FLAGS_TAKING_A_VALUE.has(token)) {
      if (GH_API_IMPLICIT_POST_FLAGS.has(token) && method === null) method = "POST";
      index += 1;
      continue;
    }
    if (token.startsWith("-")) continue;
    if (endpoint === null) endpoint = token;
  }
  return { endpoint, method };
}

function graphqlMutationText(text) {
  const start = text.search(GRAPHQL_MUTATION_KEYWORD);
  return start === -1 ? null : text.slice(start);
}

function graphqlMutationAction(text) {
  const mutation = graphqlMutationText(text);
  if (mutation === null) return null;
  const names = [...mutation.matchAll(GH_GRAPHQL_COMMENT_MUTATIONS)].map((match) => match[1]);
  if (names.length === 0) return null;
  if (names.some((name) => GRAPHQL_CREATE_MUTATION.test(name))) return "create";
  return names.some((name) => GRAPHQL_UPDATE_MUTATION.test(name)) ? "update" : "delete";
}

export function ghApiCommentAction(normalized, expands) {
  const rest = ghApiArgs(normalized);
  const { endpoint, method } = ghApiEndpointAndMethod(rest);
  if (endpoint && GRAPHQL_ENDPOINT.test(endpoint)) {
    const opaqueQuery = rest.some(
      (token) => token.startsWith("query=@") || (expands && token.startsWith("query=") && /[$`]/.test(token)),
    );
    if (rest.includes("--input") || opaqueQuery) {
      return { subject: "gh api graphql (query source opaque to the hook)", action: "opaque" };
    }
    const action = graphqlMutationAction(normalized.join(" "));
    return action ? { subject: "gh api graphql", action } : null;
  }
  if (!endpoint || !GH_API_COMMENTS_PATH.test(endpoint) || !Object.hasOwn(GH_API_REST_ACTIONS, method || "")) return null;
  return { subject: `gh api ${endpoint}`, action: GH_API_REST_ACTIONS[method] };
}

export function ghApiCommentWrite(normalized, expands) {
  const write = ghApiCommentAction(normalized, expands);
  return write ? write.subject : null;
}

function ghApiPullRequestAction(normalized) {
  const { endpoint, method } = ghApiEndpointAndMethod(ghApiArgs(normalized));
  if (!endpoint) return null;
  const create = { subject: `gh api ${endpoint}`, action: "create", resource: "pull request" };
  if (GRAPHQL_ENDPOINT.test(endpoint)) {
    const mutation = graphqlMutationText(normalized.join(" "));
    return mutation !== null && GH_GRAPHQL_PULL_REQUEST_MUTATIONS.test(mutation) ? create : null;
  }
  if (GH_API_PULL_MERGE_PATH.test(endpoint)) return method === "PUT" ? create : null;
  if (GH_API_ISSUE_PATH.test(endpoint)) return method === "PATCH" ? { ...create, action: "edit" } : null;
  if (!GH_API_PULLS_PATH.test(endpoint)) return null;
  if (method === "POST") return create;
  return method === "PATCH" ? { ...create, action: "edit" } : null;
}

const GH_API_PULL_COLLECTION_PATH = /\/pulls\/?([?#]|$)/i;
const GH_API_PULL_ONE_PATH = /\/pulls\/[^/?#]+\/?([?#]|$)/i;
const GH_API_PULL_REVIEWS_PATH = /\/pulls\/[^/?#]+\/reviews\/?([?#]|$)/i;
const GH_API_PULL_COMMENTS_PATH = /\/pulls\/[^/?#]+\/comments\/?([?#]|$)/i;
const GH_API_ISSUE_COMMENTS_PATH = /\/issues\/[^/?#]+\/comments\/?([?#]|$)/i;

// The commands below are declared in smith-style/scripts/attribution-signatures.json,
// each with only flags its signature declares.
const CREATE = { verb: "create", command: "gh pr create --title «title» --body-file «file»" };
const EDIT = { verb: "edit", command: "gh pr edit «n» --title «title» --body-file «file»" };
const MERGE = { verb: "merge", command: "gh pr merge «n» --squash --subject «title» --body-file «file»" };
const AUTO_MERGE = { verb: "merge", command: "gh pr merge «n» --auto" };
const REVERT = { verb: "revert", command: "gh pr revert «n» --body-file «file»" };
const REVIEW = {
  verb: "review",
  command: "gh pr review «n» --approve|--request-changes|--comment --body-file «file», or gh pr-review review --submit",
};
const REVIEW_COMMENT = { verb: "write", command: "gh pr-review review --add-comment --body «text»" };
const THREAD_REPLY = { verb: "write", command: "gh pr-review comments reply --thread-id «id» --body «text»" };
const PULL_COMMENT = {
  verb: "write",
  command: `${REVIEW_COMMENT.command} for a new comment, or ${THREAD_REPLY.command} for a reply`,
};
const COMMENT = {
  verb: "write",
  command: "gh pr comment «n» --body-file «file» for a pull request, or gh issue comment «n» --body-file «file» for an issue",
};
const EDIT_OF_AN_ISSUE = {
  ...EDIT,
  command: `${EDIT.command} for a pull request`,
  note: "Note: no command is declared for editing an issue.",
};
const GH_API_REST_DENIALS = [
  [GH_API_PULL_COLLECTION_PATH, "POST", CREATE],
  [GH_API_PULL_ONE_PATH, "PATCH", EDIT],
  [GH_API_PULL_MERGE_PATH, "PUT", MERGE],
  [GH_API_PULL_REVIEWS_PATH, "POST", REVIEW],
  [GH_API_PULL_COMMENTS_PATH, "POST", PULL_COMMENT],
  [GH_API_ISSUE_COMMENTS_PATH, "POST", COMMENT],
  [GH_API_ISSUE_PATH, "PATCH", EDIT_OF_AN_ISSUE],
];
const GH_API_GRAPHQL_DENIALS = {
  createPullRequest: CREATE,
  updatePullRequest: EDIT,
  mergePullRequest: MERGE,
  enablePullRequestAutoMerge: AUTO_MERGE,
  revertPullRequest: REVERT,
  addComment: COMMENT,
  addPullRequestReview: REVIEW,
  submitPullRequestReview: REVIEW,
  addPullRequestReviewComment: REVIEW_COMMENT,
  addPullRequestReviewThread: REVIEW_COMMENT,
  addPullRequestReviewThreadReply: THREAD_REPLY,
};

const GRAPHQL_FIELD_OR_DIRECTIVE = /(@)?([A-Za-z_]\w*)(\s*:)?/g;
const GRAPHQL_MUTATION_HEADER = /^\s*mutation\b[^{]*$/;
const GRAPHQL_GROUP_CHARACTERS = "{}()";

// The text with string values and # comments blanked; null when a string does not close.
function withoutGraphqlLiterals(text) {
  let result = "";
  let index = 0;
  while (index < text.length) {
    if (text.startsWith('"""', index)) {
      let end = index + 3;
      while (end < text.length && !text.startsWith('"""', end)) end += text.startsWith('\\"""', end) ? 4 : 1;
      if (end >= text.length) return null;
      result += " ";
      index = end + 3;
    } else if (text[index] === '"') {
      let end = index + 1;
      while (end < text.length && text[end] !== '"') end += text[end] === "\\" ? 2 : 1;
      if (end >= text.length) return null;
      result += " ";
      index = end + 1;
    } else if (text[index] === "#") {
      const end = text.indexOf("\n", index);
      index = end === -1 ? text.length : end;
    } else {
      result += text[index];
      index += 1;
    }
  }
  return result;
}

// The top-level fields of the one mutation a document holds, aliases removed; null on any doubt
// (another operation, a fragment spread, a selection set that does not close).
function graphqlMutationFields(query) {
  const text = withoutGraphqlLiterals(query);
  if (text === null || text.includes("...")) return null;
  const open = text.indexOf("{");
  if (open === -1 || !GRAPHQL_MUTATION_HEADER.test(text.slice(0, open))) return null;
  let braces = 0;
  let parens = 0;
  let top = "";
  for (let index = open; index < text.length; index += 1) {
    const character = text[index];
    if (character === "{") braces += 1;
    else if (character === "}") braces -= 1;
    else if (character === "(") parens += 1;
    else if (character === ")") parens -= 1;
    if (braces < 0 || parens < 0) return null;
    if (braces === 0) {
      if (parens !== 0 || text.slice(index + 1).trim() !== "") return null;
      return [...top.matchAll(GRAPHQL_FIELD_OR_DIRECTIVE)].filter((match) => !match[1] && !match[3]).map((match) => match[2]);
    }
    if (braces === 1 && parens === 0) top += GRAPHQL_GROUP_CHARACTERS.includes(character) ? " " : character;
  }
  return null;
}

function opaqueGraphqlSource(rest, expands) {
  return (
    rest.includes("--input") ||
    rest.some((token) => token.startsWith("query=@") || (expands && token.startsWith("query=") && /[$`]/.test(token)))
  );
}

const GH_API_QUERY_FIELD_FLAGS = new Set(["-f", "--raw-field", "-F", "--field"]);
// Every name of GH_GRAPHQL_PULL_REQUEST_MUTATIONS is a key of the declared map.
const GRAPHQL_DECLARED_NAME_THEN_BREAK = new RegExp(`\\b(${Object.keys(GH_API_GRAPHQL_DENIALS).join("|")})(?=[\\s({])`);

// The values of the query request fields only; --template, --jq and other flags never count.
function graphqlQueries(rest) {
  return rest.flatMap((token, index) =>
    GH_API_QUERY_FIELD_FLAGS.has(rest[index - 1]) && token.startsWith("query=") ? [token.slice("query=".length)] : [],
  );
}

function graphqlDenial(rest, expands) {
  if (opaqueGraphqlSource(rest, expands)) return null;
  const queries = graphqlQueries(rest);
  if (queries.length !== 1) return null;
  const names = graphqlMutationFields(queries[0]);
  if (names === null || names.length === 0 || !names.every((name) => Object.hasOwn(GH_API_GRAPHQL_DENIALS, name))) return null;
  const entries = [...new Set(names.map((name) => GH_API_GRAPHQL_DENIALS[name]))];
  return {
    subject: "gh api graphql",
    verb: [...new Set(entries.map((entry) => entry.verb))].join(" or "),
    command: entries.map((entry) => entry.command).join(", or "),
  };
}

// A graphql call that is not denied still asks when a pull request mutation is in it but the guard
// cannot say it is all declared: a declared and an unlisted field together, or a document that is
// not read in full and names a declared or pull request mutation outside its strings and comments.
function graphqlAsks(rest, expands) {
  if (opaqueGraphqlSource(rest, expands)) return false;
  return graphqlQueries(rest).some((query) => {
    const names = graphqlMutationFields(query);
    if (names !== null) {
      const declared = names.filter((name) => Object.hasOwn(GH_API_GRAPHQL_DENIALS, name));
      return declared.length > 0 && declared.length < names.length;
    }
    return GRAPHQL_DECLARED_NAME_THEN_BREAK.test(withoutGraphqlLiterals(query) ?? query);
  });
}

export function ghApiGraphqlAsk(normalized, expands) {
  const rest = ghApiArgs(normalized);
  const { endpoint } = ghApiEndpointAndMethod(rest);
  return Boolean(endpoint) && GRAPHQL_ENDPOINT.test(endpoint) && graphqlAsks(rest, expands) ? "gh api graphql" : null;
}

// A gh api write of pull request text for which a gh command is declared; null otherwise.
export function ghApiDenial(normalized, expands) {
  const rest = ghApiArgs(normalized);
  const { endpoint, method } = ghApiEndpointAndMethod(rest);
  if (!endpoint) return null;
  if (GRAPHQL_ENDPOINT.test(endpoint)) return graphqlDenial(rest, expands);
  const found = GH_API_REST_DENIALS.find(([path, verb]) => verb === method && path.test(endpoint));
  return found ? { subject: `gh api ${endpoint}`, ...found[2] } : null;
}

export function ghApiPrTextAction(normalized, expands) {
  return ghApiPullRequestAction(normalized) || ghApiCommentAction(normalized, expands);
}
