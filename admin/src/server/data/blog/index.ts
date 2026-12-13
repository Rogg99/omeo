import type { BodyOf, Page, QueryOf, Result, Schemas, StaffContext } from "../types";

export type BlogCommentRow = Schemas["AdminBlogCommentRow"];
export type BlogCommentQueue = NonNullable<QueryOf<"adminListBlogComments">["queue"]>;
export type BlogCommentsQuery = QueryOf<"adminListBlogComments">;
export type ModerateInput = BodyOf<"adminModerateBlogComment">;
export type ModerationCounts = { pending: number; reported: number; hidden: number };

export interface BlogModerationRepository {
  /** File demandée (en attente par défaut) et effectif de chaque file. */
  comments(query: BlogCommentsQuery, ctx: StaffContext): Promise<Result<Page<BlogCommentRow> & { counts: ModerationCounts }>>;
  /** null : commentaire supprimé. */
  moderate(id: string, input: ModerateInput, ctx: StaffContext): Promise<Result<BlogCommentRow | null>>;
}
