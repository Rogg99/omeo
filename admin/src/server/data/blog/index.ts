import type { BodyOf, Page, QueryOf, Result, Schemas, StaffContext } from "../types";

export type BlogCommentRow = Schemas["AdminBlogCommentRow"];
export type BlogCommentQueue = NonNullable<QueryOf<"adminListBlogComments">["queue"]>;
export type BlogCommentsQuery = QueryOf<"adminListBlogComments">;
export type ModerateInput = BodyOf<"adminModerateBlogComment">;
export type ModerationCounts = { pending: number; reported: number; hidden: number };
export type BlogTopic = Schemas["AdminBlogTopic"];
export type BlogTopicPillar = Schemas["AdminBlogTopicPillar"];
export type BlogTopicView = NonNullable<QueryOf<"adminListBlogTopics">["view"]>;
export type BlogTopicsQuery = QueryOf<"adminListBlogTopics">;
export type BlogTopicCounts = { ideas: number; refresh: number; rejected: number };
export type CreateTopicInput = BodyOf<"adminCreateBlogTopic">;
export type TopicActionInput = BodyOf<"adminBlogTopicAction">;

export interface BlogModerationRepository {
  /** File demandée (en attente par défaut) et effectif de chaque file. */
  comments(
    query: BlogCommentsQuery,
    ctx: StaffContext,
  ): Promise<Result<Page<BlogCommentRow> & { counts: ModerationCounts }>>;
  /** null : commentaire supprimé. */
  moderate(id: string, input: ModerateInput, ctx: StaffContext): Promise<Result<BlogCommentRow | null>>;
  /** Idées de sujets du bot, suggestions de mise à jour, sujets en cours ; rubriques pour le formulaire. */
  topics(
    query: BlogTopicsQuery,
    ctx: StaffContext,
  ): Promise<Result<Page<BlogTopic> & { counts: BlogTopicCounts; pillars: BlogTopicPillar[] }>>;
  createTopic(input: CreateTopicInput, ctx: StaffContext): Promise<Result<BlogTopic>>;
  /** null : sujet supprimé. */
  topicAction(id: string, input: TopicActionInput, ctx: StaffContext): Promise<Result<BlogTopic | null>>;
}
