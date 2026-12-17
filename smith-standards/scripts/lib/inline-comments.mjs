const SLASH_COMMENT_OR_BLOCK_CONTINUATION = /^(\/\/|\/\*|\*([\s/]|$))/;
const HASH_COMMENT_EXCEPT_SHEBANG = /^#(?!!)/;

const COMMENT_PATTERN_BY_EXTENSION = {
  ".js": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".mjs": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".cjs": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".ts": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".mts": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".cts": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".tsx": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".jsx": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".c": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".h": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".cc": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".cpp": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".hpp": SLASH_COMMENT_OR_BLOCK_CONTINUATION,
  ".py": HASH_COMMENT_EXCEPT_SHEBANG,
  ".sh": HASH_COMMENT_EXCEPT_SHEBANG,
  ".bash": HASH_COMMENT_EXCEPT_SHEBANG,
  ".zsh": HASH_COMMENT_EXCEPT_SHEBANG,
};

const STANDARDS_REMINDER =
  "@smith-standards (Inline Comments section): NEVER add inline comments to code. " +
  "A flagged block is regenerated without the comment, with the information it carried moved into names or extracted functions. " +
  "When the block is still flagged after 2 regenerations, the reply shows the flagged comment and asks the user what to do with its information. " +
  "Allowed exceptions: config file value documentation (.env).";


// Judges the text an edit adds to a file. `path` names the file whose extension
// picks the comment syntax. Returns null, or { message } when the text adds
// comment blocks to a file of a language it knows.
export function judgeInlineComments(extension, content) {
  const commentPattern = COMMENT_PATTERN_BY_EXTENSION[extension];
  if (!commentPattern) return null;
  if (typeof content !== "string" || !content) return null;

  let commentBlocks = 0;
  let inBlock = false;

  for (const line of content.split("\n")) {
    const trimmed = line.trim();
    if (!trimmed) {
      inBlock = false;
      continue;
    }

    const isComment = commentPattern.test(trimmed);
    if (isComment && !inBlock) {
      commentBlocks += 1;
      inBlock = true;
    } else if (!isComment) {
      inBlock = false;
    }
  }

  if (commentBlocks === 0) return null;
  return { message: `inline-comment-lint: this edit adds ${commentBlocks} comment block(s). ` + STANDARDS_REMINDER };
}
