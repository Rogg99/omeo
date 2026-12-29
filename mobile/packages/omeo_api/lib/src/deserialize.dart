import 'package:omeo_api/src/model/accept_annotator_invitation_request.dart';
import 'package:omeo_api/src/model/activity.dart';
import 'package:omeo_api/src/model/activity_input.dart';
import 'package:omeo_api/src/model/activity_overview.dart';
import 'package:omeo_api/src/model/activity_overview_balance_week_inner.dart';
import 'package:omeo_api/src/model/activity_overview_week_summary.dart';
import 'package:omeo_api/src/model/activity_write_result.dart';
import 'package:omeo_api/src/model/ad_campaign.dart';
import 'package:omeo_api/src/model/ad_campaign_input.dart';
import 'package:omeo_api/src/model/ad_campaign_input_segment.dart';
import 'package:omeo_api/src/model/add_water201_response.dart';
import 'package:omeo_api/src/model/add_water_request.dart';
import 'package:omeo_api/src/model/add_weight201_response.dart';
import 'package:omeo_api/src/model/add_weight_request.dart';
import 'package:omeo_api/src/model/admin_ad_campaign_action_request.dart';
import 'package:omeo_api/src/model/admin_annotator_adjustment_input.dart';
import 'package:omeo_api/src/model/admin_annotator_detail.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_adjustments.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_breakdown.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_events.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_history.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_warnings.dart';
import 'package:omeo_api/src/model/admin_annotator_detail_all_of_weak_dishes.dart';
import 'package:omeo_api/src/model/admin_annotator_invitation.dart';
import 'package:omeo_api/src/model/admin_annotator_row.dart';
import 'package:omeo_api/src/model/admin_annotator_status_input.dart';
import 'package:omeo_api/src/model/admin_badge.dart';
import 'package:omeo_api/src/model/admin_blog_article.dart';
import 'package:omeo_api/src/model/admin_blog_article_faq_inner.dart';
import 'package:omeo_api/src/model/admin_blog_article_quotes_inner.dart';
import 'package:omeo_api/src/model/admin_blog_comment_row.dart';
import 'package:omeo_api/src/model/admin_blog_comment_row_article.dart';
import 'package:omeo_api/src/model/admin_blog_comment_row_author.dart';
import 'package:omeo_api/src/model/admin_blog_pillar.dart';
import 'package:omeo_api/src/model/admin_blog_source.dart';
import 'package:omeo_api/src/model/admin_blog_topic.dart';
import 'package:omeo_api/src/model/admin_blog_topic_action_request.dart';
import 'package:omeo_api/src/model/admin_blog_topic_article.dart';
import 'package:omeo_api/src/model/admin_blog_topic_pillar.dart';
import 'package:omeo_api/src/model/admin_cancel_payroll_paid_request.dart';
import 'package:omeo_api/src/model/admin_challenge.dart';
import 'package:omeo_api/src/model/admin_city.dart';
import 'package:omeo_api/src/model/admin_content_item.dart';
import 'package:omeo_api/src/model/admin_content_payload.dart';
import 'package:omeo_api/src/model/admin_content_payload_data.dart';
import 'package:omeo_api/src/model/admin_content_row.dart';
import 'package:omeo_api/src/model/admin_create_annotator_invitation201_response.dart';
import 'package:omeo_api/src/model/admin_create_annotator_invitation_request.dart';
import 'package:omeo_api/src/model/admin_create_announcement_request.dart';
import 'package:omeo_api/src/model/admin_create_blog_topic_request.dart';
import 'package:omeo_api/src/model/admin_create_media_upload_request.dart';
import 'package:omeo_api/src/model/admin_create_payment_proof_upload_request.dart';
import 'package:omeo_api/src/model/admin_create_tracked_link_request.dart';
import 'package:omeo_api/src/model/admin_dashboard.dart';
import 'package:omeo_api/src/model/admin_dashboard_active_users.dart';
import 'package:omeo_api/src/model/admin_dashboard_retention.dart';
import 'package:omeo_api/src/model/admin_dashboard_revenue_by_channel_inner.dart';
import 'package:omeo_api/src/model/admin_decide_approval_request.dart';
import 'package:omeo_api/src/model/admin_decide_beta_tester_request.dart';
import 'package:omeo_api/src/model/admin_dish.dart';
import 'package:omeo_api/src/model/admin_estimate_audience200_response.dart';
import 'package:omeo_api/src/model/admin_exercise.dart';
import 'package:omeo_api/src/model/admin_faq.dart';
import 'package:omeo_api/src/model/admin_feedback_detail.dart';
import 'package:omeo_api/src/model/admin_feedback_row.dart';
import 'package:omeo_api/src/model/admin_feedback_stats.dart';
import 'package:omeo_api/src/model/admin_feedback_stats_by_country_inner.dart';
import 'package:omeo_api/src/model/admin_feedback_stats_by_dish_inner.dart';
import 'package:omeo_api/src/model/admin_feedback_stats_top_contested_inner.dart';
import 'package:omeo_api/src/model/admin_food.dart';
import 'package:omeo_api/src/model/admin_freeze_country_request.dart';
import 'package:omeo_api/src/model/admin_get_partner_dashboard200_response.dart';
import 'package:omeo_api/src/model/admin_get_payroll_proof200_response.dart';
import 'package:omeo_api/src/model/admin_invite_staff_request.dart';
import 'package:omeo_api/src/model/admin_legal.dart';
import 'package:omeo_api/src/model/admin_level.dart';
import 'package:omeo_api/src/model/admin_list_ad_campaigns200_response.dart';
import 'package:omeo_api/src/model/admin_list_annotator_invitations200_response.dart';
import 'package:omeo_api/src/model/admin_list_annotator_payroll200_response.dart';
import 'package:omeo_api/src/model/admin_list_annotators200_response.dart';
import 'package:omeo_api/src/model/admin_list_announcements200_response.dart';
import 'package:omeo_api/src/model/admin_list_approvals200_response.dart';
import 'package:omeo_api/src/model/admin_list_audit200_response.dart';
import 'package:omeo_api/src/model/admin_list_beta_testers200_response.dart';
import 'package:omeo_api/src/model/admin_list_blog_comments200_response.dart';
import 'package:omeo_api/src/model/admin_list_blog_comments200_response_all_of_counts.dart';
import 'package:omeo_api/src/model/admin_list_blog_topics200_response.dart';
import 'package:omeo_api/src/model/admin_list_blog_topics200_response_all_of_counts.dart';
import 'package:omeo_api/src/model/admin_list_campaigns200_response.dart';
import 'package:omeo_api/src/model/admin_list_content200_response.dart';
import 'package:omeo_api/src/model/admin_list_country_freezes200_response.dart';
import 'package:omeo_api/src/model/admin_list_feedback200_response.dart';
import 'package:omeo_api/src/model/admin_list_marketing_assets200_response.dart';
import 'package:omeo_api/src/model/admin_list_marketing_decisions200_response.dart';
import 'package:omeo_api/src/model/admin_list_marketing_templates200_response.dart';
import 'package:omeo_api/src/model/admin_list_moments200_response.dart';
import 'package:omeo_api/src/model/admin_list_partners200_response.dart';
import 'package:omeo_api/src/model/admin_list_payments200_response.dart';
import 'package:omeo_api/src/model/admin_list_promo_codes200_response.dart';
import 'package:omeo_api/src/model/admin_list_publications200_response.dart';
import 'package:omeo_api/src/model/admin_list_reply_templates200_response_inner.dart';
import 'package:omeo_api/src/model/admin_list_retention_cases200_response.dart';
import 'package:omeo_api/src/model/admin_list_revisions200_response_inner.dart';
import 'package:omeo_api/src/model/admin_list_subscriptions200_response.dart';
import 'package:omeo_api/src/model/admin_list_tickets200_response.dart';
import 'package:omeo_api/src/model/admin_list_tracked_links200_response.dart';
import 'package:omeo_api/src/model/admin_list_users200_response.dart';
import 'package:omeo_api/src/model/admin_machine_translate_request.dart';
import 'package:omeo_api/src/model/admin_mark_paid_input.dart';
import 'package:omeo_api/src/model/admin_moderate_blog_comment_request.dart';
import 'package:omeo_api/src/model/admin_payment_row.dart';
import 'package:omeo_api/src/model/admin_payout_summary.dart';
import 'package:omeo_api/src/model/admin_payroll_row.dart';
import 'package:omeo_api/src/model/admin_payroll_row_all_of_annotator.dart';
import 'package:omeo_api/src/model/admin_payroll_statement.dart';
import 'package:omeo_api/src/model/admin_payroll_statement_all_of_payment.dart';
import 'package:omeo_api/src/model/admin_payroll_summary.dart';
import 'package:omeo_api/src/model/admin_plan.dart';
import 'package:omeo_api/src/model/admin_plan_web_product_ids.dart';
import 'package:omeo_api/src/model/admin_plant.dart';
import 'package:omeo_api/src/model/admin_point_rule.dart';
import 'package:omeo_api/src/model/admin_prevention_tip.dart';
import 'package:omeo_api/src/model/admin_program.dart';
import 'package:omeo_api/src/model/admin_program_days_inner.dart';
import 'package:omeo_api/src/model/admin_program_days_inner_tasks_inner.dart';
import 'package:omeo_api/src/model/admin_publication_action_request.dart';
import 'package:omeo_api/src/model/admin_recipe.dart';
import 'package:omeo_api/src/model/admin_recipe_ingredients_inner.dart';
import 'package:omeo_api/src/model/admin_recipe_steps_inner.dart';
import 'package:omeo_api/src/model/admin_refund_payment_request.dart';
import 'package:omeo_api/src/model/admin_reply_ticket_request.dart';
import 'package:omeo_api/src/model/admin_resend_payroll_report200_response.dart';
import 'package:omeo_api/src/model/admin_resend_payroll_report_request.dart';
import 'package:omeo_api/src/model/admin_resolve_feedback200_response.dart';
import 'package:omeo_api/src/model/admin_resolve_feedback_request.dart';
import 'package:omeo_api/src/model/admin_resolve_marketing_decision_request.dart';
import 'package:omeo_api/src/model/admin_revise_marketing_asset_request.dart';
import 'package:omeo_api/src/model/admin_seed_moments200_response.dart';
import 'package:omeo_api/src/model/admin_seed_moments_request.dart';
import 'package:omeo_api/src/model/admin_send_beta_release200_response.dart';
import 'package:omeo_api/src/model/admin_setup_mfa200_response.dart';
import 'package:omeo_api/src/model/admin_setup_mfa_request.dart';
import 'package:omeo_api/src/model/admin_subscription_row.dart';
import 'package:omeo_api/src/model/admin_ticket_row.dart';
import 'package:omeo_api/src/model/admin_transition_content_request.dart';
import 'package:omeo_api/src/model/admin_translation_coverage200_response_inner.dart';
import 'package:omeo_api/src/model/admin_update_staff_request.dart';
import 'package:omeo_api/src/model/admin_update_ticket_request.dart';
import 'package:omeo_api/src/model/admin_user_action_input.dart';
import 'package:omeo_api/src/model/admin_user_detail.dart';
import 'package:omeo_api/src/model/admin_user_detail_all_of_stats.dart';
import 'package:omeo_api/src/model/admin_user_health.dart';
import 'package:omeo_api/src/model/admin_user_row.dart';
import 'package:omeo_api/src/model/admin_workout.dart';
import 'package:omeo_api/src/model/admin_workout_steps_inner.dart';
import 'package:omeo_api/src/model/analysis.dart';
import 'package:omeo_api/src/model/analysis_alternative.dart';
import 'package:omeo_api/src/model/analysis_item.dart';
import 'package:omeo_api/src/model/annotation_arbitration_list.dart';
import 'package:omeo_api/src/model/annotation_candidates.dart';
import 'package:omeo_api/src/model/annotation_candidates_items_inner.dart';
import 'package:omeo_api/src/model/annotation_card.dart';
import 'package:omeo_api/src/model/annotation_card_alternatives_inner.dart';
import 'package:omeo_api/src/model/annotation_card_predicted.dart';
import 'package:omeo_api/src/model/annotation_decision.dart';
import 'package:omeo_api/src/model/annotation_decision_input.dart';
import 'package:omeo_api/src/model/annotation_dish_detail.dart';
import 'package:omeo_api/src/model/annotation_dish_detail_breakdown.dart';
import 'package:omeo_api/src/model/annotation_dish_detail_breakdown_corrections_inner.dart';
import 'package:omeo_api/src/model/annotation_dish_detail_photos_inner.dart';
import 'package:omeo_api/src/model/annotation_dish_detail_rules_inner.dart';
import 'package:omeo_api/src/model/annotation_dish_ref.dart';
import 'package:omeo_api/src/model/annotation_dish_summary.dart';
import 'package:omeo_api/src/model/annotation_dishes.dart';
import 'package:omeo_api/src/model/annotation_dishes_confusions_inner.dart';
import 'package:omeo_api/src/model/annotation_dispute.dart';
import 'package:omeo_api/src/model/annotation_field_photo.dart';
import 'package:omeo_api/src/model/annotation_field_photo_input.dart';
import 'package:omeo_api/src/model/annotation_foods.dart';
import 'package:omeo_api/src/model/annotation_foods_items_inner.dart';
import 'package:omeo_api/src/model/annotation_ingredient.dart';
import 'package:omeo_api/src/model/annotation_review.dart';
import 'package:omeo_api/src/model/annotation_review_control.dart';
import 'package:omeo_api/src/model/annotation_review_control_expected.dart';
import 'package:omeo_api/src/model/annotation_review_input.dart';
import 'package:omeo_api/src/model/annotation_review_input_items_inner.dart';
import 'package:omeo_api/src/model/annotation_vote.dart';
import 'package:omeo_api/src/model/annotation_vote_dish.dart';
import 'package:omeo_api/src/model/annotation_vote_voters_inner.dart';
import 'package:omeo_api/src/model/annotator.dart';
import 'package:omeo_api/src/model/annotator_payout_code.dart';
import 'package:omeo_api/src/model/annotator_payout_method.dart';
import 'package:omeo_api/src/model/annotator_payout_method_input.dart';
import 'package:omeo_api/src/model/annotator_payroll.dart';
import 'package:omeo_api/src/model/annotator_payroll_statement.dart';
import 'package:omeo_api/src/model/annotator_payroll_week.dart';
import 'package:omeo_api/src/model/annotator_reliability.dart';
import 'package:omeo_api/src/model/annotator_reliability_retrain.dart';
import 'package:omeo_api/src/model/annotator_stats.dart';
import 'package:omeo_api/src/model/annotator_stats_badges_inner.dart';
import 'package:omeo_api/src/model/annotator_stats_leaderboard.dart';
import 'package:omeo_api/src/model/annotator_stats_leaderboard_top_inner.dart';
import 'package:omeo_api/src/model/annotator_stats_reliability_history_inner.dart';
import 'package:omeo_api/src/model/annotator_stats_weak_dishes_inner.dart';
import 'package:omeo_api/src/model/annotator_warning.dart';
import 'package:omeo_api/src/model/annotator_warnings.dart';
import 'package:omeo_api/src/model/answer_retention_offer_request.dart';
import 'package:omeo_api/src/model/app_config.dart';
import 'package:omeo_api/src/model/app_config_min_version.dart';
import 'package:omeo_api/src/model/app_config_store_urls.dart';
import 'package:omeo_api/src/model/app_config_store_visible.dart';
import 'package:omeo_api/src/model/app_config_trial_days.dart';
import 'package:omeo_api/src/model/app_store_notification_request.dart';
import 'package:omeo_api/src/model/app_store_purchase_input.dart';
import 'package:omeo_api/src/model/approval_request.dart';
import 'package:omeo_api/src/model/attribution_input.dart';
import 'package:omeo_api/src/model/audit_entry.dart';
import 'package:omeo_api/src/model/auth_result.dart';
import 'package:omeo_api/src/model/badge_ref.dart';
import 'package:omeo_api/src/model/balance.dart';
import 'package:omeo_api/src/model/beta_signup_input.dart';
import 'package:omeo_api/src/model/beta_tester.dart';
import 'package:omeo_api/src/model/beta_token.dart';
import 'package:omeo_api/src/model/blog_article.dart';
import 'package:omeo_api/src/model/blog_article_all_of_cover_credit.dart';
import 'package:omeo_api/src/model/blog_article_all_of_faq.dart';
import 'package:omeo_api/src/model/blog_article_all_of_quotes.dart';
import 'package:omeo_api/src/model/blog_article_all_of_seo.dart';
import 'package:omeo_api/src/model/blog_article_all_of_sources.dart';
import 'package:omeo_api/src/model/blog_article_summary.dart';
import 'package:omeo_api/src/model/blog_comment.dart';
import 'package:omeo_api/src/model/blog_comment_author.dart';
import 'package:omeo_api/src/model/blog_like_state.dart';
import 'package:omeo_api/src/model/blog_pillar.dart';
import 'package:omeo_api/src/model/blog_pillar_ref.dart';
import 'package:omeo_api/src/model/campaign.dart';
import 'package:omeo_api/src/model/campaign_input.dart';
import 'package:omeo_api/src/model/cancel_flow_input.dart';
import 'package:omeo_api/src/model/cancel_flow_result.dart';
import 'package:omeo_api/src/model/challenge_summary.dart';
import 'package:omeo_api/src/model/challenge_today.dart';
import 'package:omeo_api/src/model/change_email_request.dart';
import 'package:omeo_api/src/model/change_password_request.dart';
import 'package:omeo_api/src/model/check_challenge_day200_response.dart';
import 'package:omeo_api/src/model/check_challenge_day_request.dart';
import 'package:omeo_api/src/model/check_invite_code200_response.dart';
import 'package:omeo_api/src/model/check_invite_code_request.dart';
import 'package:omeo_api/src/model/check_program_task200_response.dart';
import 'package:omeo_api/src/model/check_program_task_request.dart';
import 'package:omeo_api/src/model/check_promo_code200_response.dart';
import 'package:omeo_api/src/model/check_promo_code_request.dart';
import 'package:omeo_api/src/model/city.dart';
import 'package:omeo_api/src/model/complete_workout_session201_response.dart';
import 'package:omeo_api/src/model/complete_workout_session201_response_challenge.dart';
import 'package:omeo_api/src/model/complete_workout_session_request.dart';
import 'package:omeo_api/src/model/confirm_beta_signup200_response.dart';
import 'package:omeo_api/src/model/consent_input.dart';
import 'package:omeo_api/src/model/consent_state.dart';
import 'package:omeo_api/src/model/contributions.dart';
import 'package:omeo_api/src/model/create_analysis_request.dart';
import 'package:omeo_api/src/model/create_billing_portal201_response.dart';
import 'package:omeo_api/src/model/create_billing_portal_request.dart';
import 'package:omeo_api/src/model/create_blog_comment_request.dart';
import 'package:omeo_api/src/model/create_ticket201_response.dart';
import 'package:omeo_api/src/model/create_upload_request.dart';
import 'package:omeo_api/src/model/create_web_checkout201_response.dart';
import 'package:omeo_api/src/model/create_web_checkout_request.dart';
import 'package:omeo_api/src/model/create_web_checkout_request_phone.dart';
import 'package:omeo_api/src/model/cursor_page.dart';
import 'package:omeo_api/src/model/data_export.dart';
import 'package:omeo_api/src/model/day_activity.dart';
import 'package:omeo_api/src/model/day_detail.dart';
import 'package:omeo_api/src/model/day_detail_meals_by_type_inner.dart';
import 'package:omeo_api/src/model/day_summary.dart';
import 'package:omeo_api/src/model/delete_meal200_response.dart';
import 'package:omeo_api/src/model/device_info.dart';
import 'package:omeo_api/src/model/dish_detail.dart';
import 'package:omeo_api/src/model/dish_summary.dart';
import 'package:omeo_api/src/model/duplicate_meal_request.dart';
import 'package:omeo_api/src/model/enroll_program_request.dart';
import 'package:omeo_api/src/model/enrollment.dart';
import 'package:omeo_api/src/model/entitlements.dart';
import 'package:omeo_api/src/model/exercise_detail.dart';
import 'package:omeo_api/src/model/exercise_summary.dart';
import 'package:omeo_api/src/model/feedback_input.dart';
import 'package:omeo_api/src/model/food_summary.dart';
import 'package:omeo_api/src/model/forgot_password_request.dart';
import 'package:omeo_api/src/model/gauge.dart';
import 'package:omeo_api/src/model/get_annotation_queue200_response.dart';
import 'package:omeo_api/src/model/get_blog_sitemap200_response_inner.dart';
import 'package:omeo_api/src/model/get_calendar200_response_inner.dart';
import 'package:omeo_api/src/model/get_retention_offer200_response.dart';
import 'package:omeo_api/src/model/get_survey200_response.dart';
import 'package:omeo_api/src/model/get_workout_download200_response.dart';
import 'package:omeo_api/src/model/get_workout_download200_response_files_inner.dart';
import 'package:omeo_api/src/model/google_play_purchase_input.dart';
import 'package:omeo_api/src/model/health_connection.dart';
import 'package:omeo_api/src/model/health_sync_input.dart';
import 'package:omeo_api/src/model/health_sync_input_days_inner.dart';
import 'package:omeo_api/src/model/health_sync_input_weights_inner.dart';
import 'package:omeo_api/src/model/health_sync_input_workouts_inner.dart';
import 'package:omeo_api/src/model/home.dart';
import 'package:omeo_api/src/model/home_banners_inner.dart';
import 'package:omeo_api/src/model/home_getting_started.dart';
import 'package:omeo_api/src/model/home_getting_started_items_inner.dart';
import 'package:omeo_api/src/model/home_quick_actions_inner.dart';
import 'package:omeo_api/src/model/image.dart';
import 'package:omeo_api/src/model/insight.dart';
import 'package:omeo_api/src/model/integration.dart';
import 'package:omeo_api/src/model/integration_required.dart';
import 'package:omeo_api/src/model/integration_secrets_value.dart';
import 'package:omeo_api/src/model/integration_update.dart';
import 'package:omeo_api/src/model/kpi_series.dart';
import 'package:omeo_api/src/model/kpi_series_series_inner.dart';
import 'package:omeo_api/src/model/legal_document.dart';
import 'package:omeo_api/src/model/legal_document_ref.dart';
import 'package:omeo_api/src/model/level_info.dart';
import 'package:omeo_api/src/model/link_social_account_request.dart';
import 'package:omeo_api/src/model/list_activities200_response.dart';
import 'package:omeo_api/src/model/list_blog_articles200_response.dart';
import 'package:omeo_api/src/model/list_blog_comments200_response.dart';
import 'package:omeo_api/src/model/list_consents200_response.dart';
import 'package:omeo_api/src/model/list_exercises200_response.dart';
import 'package:omeo_api/src/model/list_faq200_response_inner.dart';
import 'package:omeo_api/src/model/list_faq200_response_inner_items_inner.dart';
import 'package:omeo_api/src/model/list_insights200_response.dart';
import 'package:omeo_api/src/model/list_meals200_response.dart';
import 'package:omeo_api/src/model/list_notifications200_response.dart';
import 'package:omeo_api/src/model/list_payments200_response.dart';
import 'package:omeo_api/src/model/list_plants200_response.dart';
import 'package:omeo_api/src/model/list_point_events200_response.dart';
import 'package:omeo_api/src/model/list_recipes200_response.dart';
import 'package:omeo_api/src/model/list_social_accounts200_response_inner.dart';
import 'package:omeo_api/src/model/list_workouts200_response.dart';
import 'package:omeo_api/src/model/login_request.dart';
import 'package:omeo_api/src/model/logout_request.dart';
import 'package:omeo_api/src/model/mark_notifications_read200_response.dart';
import 'package:omeo_api/src/model/mark_notifications_read_request.dart';
import 'package:omeo_api/src/model/marketing_announcement.dart';
import 'package:omeo_api/src/model/marketing_asset.dart';
import 'package:omeo_api/src/model/marketing_asset_check_report.dart';
import 'package:omeo_api/src/model/marketing_asset_input.dart';
import 'package:omeo_api/src/model/marketing_asset_storyboard_inner.dart';
import 'package:omeo_api/src/model/marketing_decision.dart';
import 'package:omeo_api/src/model/marketing_freeze.dart';
import 'package:omeo_api/src/model/marketing_listening.dart';
import 'package:omeo_api/src/model/marketing_listening_reports_inner.dart';
import 'package:omeo_api/src/model/marketing_listening_survey90d.dart';
import 'package:omeo_api/src/model/marketing_moment.dart';
import 'package:omeo_api/src/model/marketing_moment_input.dart';
import 'package:omeo_api/src/model/marketing_moment_patch.dart';
import 'package:omeo_api/src/model/marketing_overview.dart';
import 'package:omeo_api/src/model/marketing_overview_funnel.dart';
import 'package:omeo_api/src/model/marketing_overview_retention.dart';
import 'package:omeo_api/src/model/marketing_overview_sources_inner.dart';
import 'package:omeo_api/src/model/marketing_publication.dart';
import 'package:omeo_api/src/model/marketing_publication_input.dart';
import 'package:omeo_api/src/model/marketing_template.dart';
import 'package:omeo_api/src/model/me.dart';
import 'package:omeo_api/src/model/me_preferences.dart';
import 'package:omeo_api/src/model/me_profile.dart';
import 'package:omeo_api/src/model/meal.dart';
import 'package:omeo_api/src/model/meal_input.dart';
import 'package:omeo_api/src/model/meal_item_input.dart';
import 'package:omeo_api/src/model/meal_update.dart';
import 'package:omeo_api/src/model/meal_verification.dart';
import 'package:omeo_api/src/model/meal_write_result.dart';
import 'package:omeo_api/src/model/media.dart';
import 'package:omeo_api/src/model/media_subtitles_inner.dart';
import 'package:omeo_api/src/model/merge_activity_request.dart';
import 'package:omeo_api/src/model/merge_suggestion.dart';
import 'package:omeo_api/src/model/money.dart';
import 'package:omeo_api/src/model/notification.dart';
import 'package:omeo_api/src/model/notification_preferences.dart';
import 'package:omeo_api/src/model/notification_preferences_categories.dart';
import 'package:omeo_api/src/model/notification_preferences_meal_reminder_times.dart';
import 'package:omeo_api/src/model/nutrients.dart';
import 'package:omeo_api/src/model/onboarding_profile.dart';
import 'package:omeo_api/src/model/page_meta.dart';
import 'package:omeo_api/src/model/participation.dart';
import 'package:omeo_api/src/model/participation_days_inner.dart';
import 'package:omeo_api/src/model/partner.dart';
import 'package:omeo_api/src/model/partner_dashboard.dart';
import 'package:omeo_api/src/model/partner_input.dart';
import 'package:omeo_api/src/model/partner_patch.dart';
import 'package:omeo_api/src/model/payment.dart';
import 'package:omeo_api/src/model/photo_analysis_input.dart';
import 'package:omeo_api/src/model/plan_catalog.dart';
import 'package:omeo_api/src/model/plan_catalog_comparison_inner.dart';
import 'package:omeo_api/src/model/plan_catalog_plans_inner.dart';
import 'package:omeo_api/src/model/plan_catalog_plans_inner_store_product_ids.dart';
import 'package:omeo_api/src/model/plan_catalog_web_checkout.dart';
import 'package:omeo_api/src/model/plant_detail.dart';
import 'package:omeo_api/src/model/plant_detail_all_of_contraindications.dart';
import 'package:omeo_api/src/model/plant_summary.dart';
import 'package:omeo_api/src/model/point_event.dart';
import 'package:omeo_api/src/model/prevention_overview.dart';
import 'package:omeo_api/src/model/problem.dart';
import 'package:omeo_api/src/model/problem_errors_value_inner.dart';
import 'package:omeo_api/src/model/profile_update.dart';
import 'package:omeo_api/src/model/program_day_view.dart';
import 'package:omeo_api/src/model/program_day_view_tasks_inner.dart';
import 'package:omeo_api/src/model/program_detail.dart';
import 'package:omeo_api/src/model/program_detail_all_of_rewards.dart';
import 'package:omeo_api/src/model/program_summary.dart';
import 'package:omeo_api/src/model/program_today.dart';
import 'package:omeo_api/src/model/progress.dart';
import 'package:omeo_api/src/model/progress_series_inner.dart';
import 'package:omeo_api/src/model/progress_summary_last7_inner.dart';
import 'package:omeo_api/src/model/promo_code.dart';
import 'package:omeo_api/src/model/put_analysis_feedback200_response.dart';
import 'package:omeo_api/src/model/quota.dart';
import 'package:omeo_api/src/model/quota_rule.dart';
import 'package:omeo_api/src/model/recipe_detail.dart';
import 'package:omeo_api/src/model/recipe_detail_all_of_ingredients.dart';
import 'package:omeo_api/src/model/recipe_detail_all_of_steps.dart';
import 'package:omeo_api/src/model/recipe_summary.dart';
import 'package:omeo_api/src/model/referral_overview.dart';
import 'package:omeo_api/src/model/referral_overview_referees_inner.dart';
import 'package:omeo_api/src/model/refresh_token_request.dart';
import 'package:omeo_api/src/model/register_push_device_request.dart';
import 'package:omeo_api/src/model/register_request.dart';
import 'package:omeo_api/src/model/reply_my_ticket_request.dart';
import 'package:omeo_api/src/model/report_blog_comment_request.dart';
import 'package:omeo_api/src/model/request_account_deletion200_response.dart';
import 'package:omeo_api/src/model/request_account_deletion_request.dart';
import 'package:omeo_api/src/model/request_deletion_by_email_request.dart';
import 'package:omeo_api/src/model/reset_password_request.dart';
import 'package:omeo_api/src/model/restore_purchases_request.dart';
import 'package:omeo_api/src/model/retention_case_row.dart';
import 'package:omeo_api/src/model/retention_offer.dart';
import 'package:omeo_api/src/model/retention_offer_offer.dart';
import 'package:omeo_api/src/model/reward_delta.dart';
import 'package:omeo_api/src/model/rewards_overview.dart';
import 'package:omeo_api/src/model/rewards_summary.dart';
import 'package:omeo_api/src/model/rule_def.dart';
import 'package:omeo_api/src/model/search_cities200_response.dart';
import 'package:omeo_api/src/model/search_dishes200_response.dart';
import 'package:omeo_api/src/model/search_foods200_response.dart';
import 'package:omeo_api/src/model/segment.dart';
import 'package:omeo_api/src/model/select_analysis_dish_request.dart';
import 'package:omeo_api/src/model/session.dart';
import 'package:omeo_api/src/model/set_avatar_request.dart';
import 'package:omeo_api/src/model/set_health_connection_request.dart';
import 'package:omeo_api/src/model/settings.dart';
import 'package:omeo_api/src/model/settings_ai.dart';
import 'package:omeo_api/src/model/settings_app.dart';
import 'package:omeo_api/src/model/settings_app_store_urls.dart';
import 'package:omeo_api/src/model/settings_beta.dart';
import 'package:omeo_api/src/model/settings_billing.dart';
import 'package:omeo_api/src/model/settings_challenges.dart';
import 'package:omeo_api/src/model/settings_four_eyes.dart';
import 'package:omeo_api/src/model/settings_notifications.dart';
import 'package:omeo_api/src/model/settings_nutrition.dart';
import 'package:omeo_api/src/model/settings_nutrition_min_kcal.dart';
import 'package:omeo_api/src/model/settings_referral.dart';
import 'package:omeo_api/src/model/settings_trial.dart';
import 'package:omeo_api/src/model/social_auth_request.dart';
import 'package:omeo_api/src/model/staff_auth_result.dart';
import 'package:omeo_api/src/model/staff_member.dart';
import 'package:omeo_api/src/model/step_up_mfa200_response.dart';
import 'package:omeo_api/src/model/step_up_mfa_request.dart';
import 'package:omeo_api/src/model/subscription_state.dart';
import 'package:omeo_api/src/model/subscription_state_subscription.dart';
import 'package:omeo_api/src/model/survey_input.dart';
import 'package:omeo_api/src/model/sync_health200_response.dart';
import 'package:omeo_api/src/model/targets.dart';
import 'package:omeo_api/src/model/text_analysis_input.dart';
import 'package:omeo_api/src/model/ticket_detail.dart';
import 'package:omeo_api/src/model/ticket_detail_all_of_messages.dart';
import 'package:omeo_api/src/model/ticket_input.dart';
import 'package:omeo_api/src/model/ticket_input_meta.dart';
import 'package:omeo_api/src/model/ticket_summary.dart';
import 'package:omeo_api/src/model/tokens.dart';
import 'package:omeo_api/src/model/tracked_link.dart';
import 'package:omeo_api/src/model/unsubscribe_partner_request.dart';
import 'package:omeo_api/src/model/update_blog_comment_request.dart';
import 'package:omeo_api/src/model/update_consents_request.dart';
import 'package:omeo_api/src/model/update_user_tip_request.dart';
import 'package:omeo_api/src/model/upload_ticket.dart';
import 'package:omeo_api/src/model/user_badge.dart';
import 'package:omeo_api/src/model/user_tip.dart';
import 'package:omeo_api/src/model/verified_dish.dart';
import 'package:omeo_api/src/model/verify_email_request.dart';
import 'package:omeo_api/src/model/verify_mfa_request.dart';
import 'package:omeo_api/src/model/verify_store_purchase_request.dart';
import 'package:omeo_api/src/model/water.dart';
import 'package:omeo_api/src/model/week_day.dart';
import 'package:omeo_api/src/model/weekly_card.dart';
import 'package:omeo_api/src/model/weight_overview.dart';
import 'package:omeo_api/src/model/weight_overview_series_inner.dart';
import 'package:omeo_api/src/model/workout_detail.dart';
import 'package:omeo_api/src/model/workout_detail_all_of_steps.dart';
import 'package:omeo_api/src/model/workout_summary.dart';
import 'package:omeo_api/src/model/year_review.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AcceptAnnotatorInvitationRequest':
      return AcceptAnnotatorInvitationRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Activity':
      return Activity.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ActivityInput':
      return ActivityInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ActivityOverview':
      return ActivityOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ActivityOverviewBalanceWeekInner':
      return ActivityOverviewBalanceWeekInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ActivityOverviewWeekSummary':
      return ActivityOverviewWeekSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ActivityWriteResult':
      return ActivityWriteResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdCampaign':
      return AdCampaign.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdCampaignInput':
      return AdCampaignInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdCampaignInputSegment':
      return AdCampaignInputSegment.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AddWater201Response':
      return AddWater201Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AddWaterRequest':
      return AddWaterRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AddWeight201Response':
      return AddWeight201Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AddWeightRequest':
      return AddWeightRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAdCampaignActionRequest':
      return AdminAdCampaignActionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorAdjustmentInput':
      return AdminAnnotatorAdjustmentInput.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorDetail':
      return AdminAnnotatorDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAnnotatorDetailAllOfAdjustments':
      return AdminAnnotatorDetailAllOfAdjustments.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorDetailAllOfBreakdown':
      return AdminAnnotatorDetailAllOfBreakdown.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorDetailAllOfEvents':
      return AdminAnnotatorDetailAllOfEvents.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorDetailAllOfHistory':
      return AdminAnnotatorDetailAllOfHistory.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorDetailAllOfWarnings':
      return AdminAnnotatorDetailAllOfWarnings.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorDetailAllOfWeakDishes':
      return AdminAnnotatorDetailAllOfWeakDishes.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminAnnotatorInvitation':
      return AdminAnnotatorInvitation.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAnnotatorRow':
      return AdminAnnotatorRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminAnnotatorStatusInput':
      return AdminAnnotatorStatusInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBadge':
      return AdminBadge.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminBlogArticle':
      return AdminBlogArticle.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogArticleFaqInner':
      return AdminBlogArticleFaqInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogArticleQuotesInner':
      return AdminBlogArticleQuotesInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogCommentRow':
      return AdminBlogCommentRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogCommentRowArticle':
      return AdminBlogCommentRowArticle.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogCommentRowAuthor':
      return AdminBlogCommentRowAuthor.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogPillar':
      return AdminBlogPillar.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogSource':
      return AdminBlogSource.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogTopic':
      return AdminBlogTopic.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogTopicActionRequest':
      return AdminBlogTopicActionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogTopicArticle':
      return AdminBlogTopicArticle.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminBlogTopicPillar':
      return AdminBlogTopicPillar.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCancelPayrollPaidRequest':
      return AdminCancelPayrollPaidRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminChallenge':
      return AdminChallenge.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCity':
      return AdminCity.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminContentItem':
      return AdminContentItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminContentPayload':
      return AdminContentPayload.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminContentPayloadData':
      return AdminContentPayloadData.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminContentRow':
      return AdminContentRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCreateAnnotatorInvitation201Response':
      return AdminCreateAnnotatorInvitation201Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminCreateAnnotatorInvitationRequest':
      return AdminCreateAnnotatorInvitationRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminCreateAnnouncementRequest':
      return AdminCreateAnnouncementRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminCreateBlogTopicRequest':
      return AdminCreateBlogTopicRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminCreateMediaUploadRequest':
      return AdminCreateMediaUploadRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminCreatePaymentProofUploadRequest':
      return AdminCreatePaymentProofUploadRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminCreateTrackedLinkRequest':
      return AdminCreateTrackedLinkRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDashboard':
      return AdminDashboard.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDashboardActiveUsers':
      return AdminDashboardActiveUsers.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDashboardRetention':
      return AdminDashboardRetention.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDashboardRevenueByChannelInner':
      return AdminDashboardRevenueByChannelInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDecideApprovalRequest':
      return AdminDecideApprovalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminDecideBetaTesterRequest':
      return AdminDecideBetaTesterRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminDish':
      return AdminDish.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminEstimateAudience200Response':
      return AdminEstimateAudience200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminExercise':
      return AdminExercise.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminFaq':
      return AdminFaq.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminFeedbackDetail':
      return AdminFeedbackDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminFeedbackRow':
      return AdminFeedbackRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminFeedbackStats':
      return AdminFeedbackStats.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminFeedbackStatsByCountryInner':
      return AdminFeedbackStatsByCountryInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminFeedbackStatsByDishInner':
      return AdminFeedbackStatsByDishInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminFeedbackStatsTopContestedInner':
      return AdminFeedbackStatsTopContestedInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminFood':
      return AdminFood.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminFreezeCountryRequest':
      return AdminFreezeCountryRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminGetPartnerDashboard200Response':
      return AdminGetPartnerDashboard200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminGetPayrollProof200Response':
      return AdminGetPayrollProof200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminInviteStaffRequest':
      return AdminInviteStaffRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminLegal':
      return AdminLegal.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminLevel':
      return AdminLevel.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminListAdCampaigns200Response':
      return AdminListAdCampaigns200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListAnnotatorInvitations200Response':
      return AdminListAnnotatorInvitations200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListAnnotatorPayroll200Response':
      return AdminListAnnotatorPayroll200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListAnnotators200Response':
      return AdminListAnnotators200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListAnnouncements200Response':
      return AdminListAnnouncements200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListApprovals200Response':
      return AdminListApprovals200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListAudit200Response':
      return AdminListAudit200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminListBetaTesters200Response':
      return AdminListBetaTesters200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListBlogComments200Response':
      return AdminListBlogComments200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListBlogComments200ResponseAllOfCounts':
      return AdminListBlogComments200ResponseAllOfCounts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListBlogTopics200Response':
      return AdminListBlogTopics200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListBlogTopics200ResponseAllOfCounts':
      return AdminListBlogTopics200ResponseAllOfCounts.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListCampaigns200Response':
      return AdminListCampaigns200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListContent200Response':
      return AdminListContent200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminListCountryFreezes200Response':
      return AdminListCountryFreezes200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListFeedback200Response':
      return AdminListFeedback200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListMarketingAssets200Response':
      return AdminListMarketingAssets200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListMarketingDecisions200Response':
      return AdminListMarketingDecisions200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListMarketingTemplates200Response':
      return AdminListMarketingTemplates200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListMoments200Response':
      return AdminListMoments200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminListPartners200Response':
      return AdminListPartners200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListPayments200Response':
      return AdminListPayments200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListPromoCodes200Response':
      return AdminListPromoCodes200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListPublications200Response':
      return AdminListPublications200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListReplyTemplates200ResponseInner':
      return AdminListReplyTemplates200ResponseInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListRetentionCases200Response':
      return AdminListRetentionCases200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListRevisions200ResponseInner':
      return AdminListRevisions200ResponseInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListSubscriptions200Response':
      return AdminListSubscriptions200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListTickets200Response':
      return AdminListTickets200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminListTrackedLinks200Response':
      return AdminListTrackedLinks200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminListUsers200Response':
      return AdminListUsers200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminMachineTranslateRequest':
      return AdminMachineTranslateRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminMarkPaidInput':
      return AdminMarkPaidInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminModerateBlogCommentRequest':
      return AdminModerateBlogCommentRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPaymentRow':
      return AdminPaymentRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPayoutSummary':
      return AdminPayoutSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPayrollRow':
      return AdminPayrollRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPayrollRowAllOfAnnotator':
      return AdminPayrollRowAllOfAnnotator.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPayrollStatement':
      return AdminPayrollStatement.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPayrollStatementAllOfPayment':
      return AdminPayrollStatementAllOfPayment.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPayrollSummary':
      return AdminPayrollSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPlan':
      return AdminPlan.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminPlanWebProductIds':
      return AdminPlanWebProductIds.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPlant':
      return AdminPlant.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminPointRule':
      return AdminPointRule.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminPreventionTip':
      return AdminPreventionTip.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminProgram':
      return AdminProgram.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminProgramDaysInner':
      return AdminProgramDaysInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminProgramDaysInnerTasksInner':
      return AdminProgramDaysInnerTasksInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminPublicationActionRequest':
      return AdminPublicationActionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminRecipe':
      return AdminRecipe.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminRecipeIngredientsInner':
      return AdminRecipeIngredientsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminRecipeStepsInner':
      return AdminRecipeStepsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminRefundPaymentRequest':
      return AdminRefundPaymentRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminReplyTicketRequest':
      return AdminReplyTicketRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminResendPayrollReport200Response':
      return AdminResendPayrollReport200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminResendPayrollReportRequest':
      return AdminResendPayrollReportRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminResolveFeedback200Response':
      return AdminResolveFeedback200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminResolveFeedbackRequest':
      return AdminResolveFeedbackRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminResolveMarketingDecisionRequest':
      return AdminResolveMarketingDecisionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminReviseMarketingAssetRequest':
      return AdminReviseMarketingAssetRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminSeedMoments200Response':
      return AdminSeedMoments200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSeedMomentsRequest':
      return AdminSeedMomentsRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSendBetaRelease200Response':
      return AdminSendBetaRelease200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminSetupMfa200Response':
      return AdminSetupMfa200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSetupMfaRequest':
      return AdminSetupMfaRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminSubscriptionRow':
      return AdminSubscriptionRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminTicketRow':
      return AdminTicketRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminTransitionContentRequest':
      return AdminTransitionContentRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminTranslationCoverage200ResponseInner':
      return AdminTranslationCoverage200ResponseInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AdminUpdateStaffRequest':
      return AdminUpdateStaffRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUpdateTicketRequest':
      return AdminUpdateTicketRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserActionInput':
      return AdminUserActionInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserDetail':
      return AdminUserDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserDetailAllOfStats':
      return AdminUserDetailAllOfStats.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserHealth':
      return AdminUserHealth.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AdminUserRow':
      return AdminUserRow.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminWorkout':
      return AdminWorkout.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AdminWorkoutStepsInner':
      return AdminWorkoutStepsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Analysis':
      return Analysis.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnalysisAlternative':
      return AnalysisAlternative.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnalysisItem':
      return AnalysisItem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnalysisReviewStatus':
    case 'AnnotationArbitrationList':
      return AnnotationArbitrationList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationCandidates':
      return AnnotationCandidates.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationCandidatesItemsInner':
      return AnnotationCandidatesItemsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationCard':
      return AnnotationCard.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationCardAlternativesInner':
      return AnnotationCardAlternativesInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationCardPredicted':
      return AnnotationCardPredicted.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDecision':
      return AnnotationDecision.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDecisionInput':
      return AnnotationDecisionInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDishDetail':
      return AnnotationDishDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDishDetailBreakdown':
      return AnnotationDishDetailBreakdown.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationDishDetailBreakdownCorrectionsInner':
      return AnnotationDishDetailBreakdownCorrectionsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationDishDetailPhotosInner':
      return AnnotationDishDetailPhotosInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationDishDetailRulesInner':
      return AnnotationDishDetailRulesInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationDishFamily':
    case 'AnnotationDishRef':
      return AnnotationDishRef.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDishState':
    case 'AnnotationDishSummary':
      return AnnotationDishSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDishes':
      return AnnotationDishes.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationDishesConfusionsInner':
      return AnnotationDishesConfusionsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationDispute':
      return AnnotationDispute.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationFieldPhoto':
      return AnnotationFieldPhoto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationFieldPhotoInput':
      return AnnotationFieldPhotoInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationFoods':
      return AnnotationFoods.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationFoodsItemsInner':
      return AnnotationFoodsItemsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationIngredient':
      return AnnotationIngredient.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationPortion':
    case 'AnnotationReview':
      return AnnotationReview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationReviewControl':
      return AnnotationReviewControl.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationReviewControlExpected':
      return AnnotationReviewControlExpected.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationReviewInput':
      return AnnotationReviewInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationReviewInputItemsInner':
      return AnnotationReviewInputItemsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotationVerdict':
    case 'AnnotationVote':
      return AnnotationVote.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationVoteDish':
      return AnnotationVoteDish.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotationVoteVotersInner':
      return AnnotationVoteVotersInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Annotator':
      return Annotator.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnnotatorPayoutCode':
      return AnnotatorPayoutCode.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorPayoutMethod':
      return AnnotatorPayoutMethod.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorPayoutMethodInput':
      return AnnotatorPayoutMethodInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorPayroll':
      return AnnotatorPayroll.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorPayrollStatement':
      return AnnotatorPayrollStatement.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorPayrollWeek':
      return AnnotatorPayrollWeek.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorReliability':
      return AnnotatorReliability.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorReliabilityRetrain':
      return AnnotatorReliabilityRetrain.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorStats':
      return AnnotatorStats.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorStatsBadgesInner':
      return AnnotatorStatsBadgesInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorStatsLeaderboard':
      return AnnotatorStatsLeaderboard.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorStatsLeaderboardTopInner':
      return AnnotatorStatsLeaderboardTopInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotatorStatsReliabilityHistoryInner':
      return AnnotatorStatsReliabilityHistoryInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotatorStatsWeakDishesInner':
      return AnnotatorStatsWeakDishesInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AnnotatorTier':
    case 'AnnotatorWarning':
      return AnnotatorWarning.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnnotatorWarningKind':
    case 'AnnotatorWarnings':
      return AnnotatorWarnings.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnswerRetentionOfferRequest':
      return AnswerRetentionOfferRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AppConfig':
      return AppConfig.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AppConfigMinVersion':
      return AppConfigMinVersion.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AppConfigStoreUrls':
      return AppConfigStoreUrls.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AppConfigStoreVisible':
      return AppConfigStoreVisible.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AppConfigTrialDays':
      return AppConfigTrialDays.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AppStoreNotificationRequest':
      return AppStoreNotificationRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AppStorePurchaseInput':
      return AppStorePurchaseInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ApprovalRequest':
      return ApprovalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AttributionInput':
      return AttributionInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditEntry':
      return AuditEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuthResult':
      return AuthResult.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BadgeRef':
      return BadgeRef.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Balance':
      return Balance.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BetaSignupInput':
      return BetaSignupInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BetaStatus':
    case 'BetaTester':
      return BetaTester.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BetaToken':
      return BetaToken.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BlogArticle':
      return BlogArticle.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BlogArticleAllOfCoverCredit':
      return BlogArticleAllOfCoverCredit.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogArticleAllOfFaq':
      return BlogArticleAllOfFaq.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogArticleAllOfQuotes':
      return BlogArticleAllOfQuotes.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogArticleAllOfSeo':
      return BlogArticleAllOfSeo.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogArticleAllOfSources':
      return BlogArticleAllOfSources.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogArticleSummary':
      return BlogArticleSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogComment':
      return BlogComment.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BlogCommentAuthor':
      return BlogCommentAuthor.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogLikeState':
      return BlogLikeState.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BlogPillar':
      return BlogPillar.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BlogPillarRef':
      return BlogPillarRef.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Campaign':
      return Campaign.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CampaignInput':
      return CampaignInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CancelFlowInput':
      return CancelFlowInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CancelFlowResult':
      return CancelFlowResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CancelReason':
    case 'ChallengeSummary':
      return ChallengeSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChallengeToday':
      return ChallengeToday.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChangeEmailRequest':
      return ChangeEmailRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChangePasswordRequest':
      return ChangePasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Channel':
    case 'CheckChallengeDay200Response':
      return CheckChallengeDay200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CheckChallengeDayRequest':
      return CheckChallengeDayRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CheckInviteCode200Response':
      return CheckInviteCode200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CheckInviteCodeRequest':
      return CheckInviteCodeRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CheckProgramTask200Response':
      return CheckProgramTask200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CheckProgramTaskRequest':
      return CheckProgramTaskRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CheckPromoCode200Response':
      return CheckPromoCode200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CheckPromoCodeRequest':
      return CheckPromoCodeRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'City':
      return City.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CompleteWorkoutSession201Response':
      return CompleteWorkoutSession201Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CompleteWorkoutSession201ResponseChallenge':
      return CompleteWorkoutSession201ResponseChallenge.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CompleteWorkoutSessionRequest':
      return CompleteWorkoutSessionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConfirmBetaSignup200Response':
      return ConfirmBetaSignup200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ConsentInput':
      return ConsentInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ConsentKind':
    case 'ConsentState':
      return ConsentState.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ContentStatus':
    case 'ContentTypeName':
    case 'Contributions':
      return Contributions.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateAnalysisRequest':
      return CreateAnalysisRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateBillingPortal201Response':
      return CreateBillingPortal201Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateBillingPortalRequest':
      return CreateBillingPortalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateBlogCommentRequest':
      return CreateBlogCommentRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateTicket201Response':
      return CreateTicket201Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateUploadRequest':
      return CreateUploadRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateWebCheckout201Response':
      return CreateWebCheckout201Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CreateWebCheckoutRequest':
      return CreateWebCheckoutRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateWebCheckoutRequestPhone':
      return CreateWebCheckoutRequestPhone.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CursorPage':
      return CursorPage.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DataExport':
      return DataExport.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DayActivity':
      return DayActivity.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DayDetail':
      return DayDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DayDetailMealsByTypeInner':
      return DayDetailMealsByTypeInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DaySummary':
      return DaySummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DeleteMeal200Response':
      return DeleteMeal200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DeviceInfo':
      return DeviceInfo.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DishDetail':
      return DishDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DishSummary':
      return DishSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DuplicateMealRequest':
      return DuplicateMealRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EnrollProgramRequest':
      return EnrollProgramRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Enrollment':
      return Enrollment.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Entitlements':
      return Entitlements.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ExerciseDetail':
      return ExerciseDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExerciseSummary':
      return ExerciseSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FeedbackInput':
      return FeedbackInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FeedbackReason':
    case 'FoodSummary':
      return FoodSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ForgotPasswordRequest':
      return ForgotPasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Gauge':
      return Gauge.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'GetAnnotationQueue200Response':
      return GetAnnotationQueue200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'GetBlogSitemap200ResponseInner':
      return GetBlogSitemap200ResponseInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'GetCalendar200ResponseInner':
      return GetCalendar200ResponseInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GetRetentionOffer200Response':
      return GetRetentionOffer200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'GetSurvey200Response':
      return GetSurvey200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GetWorkoutDownload200Response':
      return GetWorkoutDownload200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'GetWorkoutDownload200ResponseFilesInner':
      return GetWorkoutDownload200ResponseFilesInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Goal':
    case 'GooglePlayPurchaseInput':
      return GooglePlayPurchaseInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthConnection':
      return HealthConnection.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthSyncInput':
      return HealthSyncInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthSyncInputDaysInner':
      return HealthSyncInputDaysInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthSyncInputWeightsInner':
      return HealthSyncInputWeightsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HealthSyncInputWorkoutsInner':
      return HealthSyncInputWorkoutsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Home':
      return Home.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'HomeBannersInner':
      return HomeBannersInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HomeGettingStarted':
      return HomeGettingStarted.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HomeGettingStartedItemsInner':
      return HomeGettingStartedItemsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'HomeQuickActionsInner':
      return HomeQuickActionsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Image':
      return Image.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Insight':
      return Insight.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Integration':
      return Integration.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'IntegrationRequired':
      return IntegrationRequired.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IntegrationSecretsValue':
      return IntegrationSecretsValue.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IntegrationUpdate':
      return IntegrationUpdate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'KpiSeries':
      return KpiSeries.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'KpiSeriesSeriesInner':
      return KpiSeriesSeriesInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalDocument':
      return LegalDocument.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalDocumentRef':
      return LegalDocumentRef.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalKind':
    case 'Level':
    case 'LevelInfo':
      return LevelInfo.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LinkSocialAccountRequest':
      return LinkSocialAccountRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListActivities200Response':
      return ListActivities200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListBlogArticles200Response':
      return ListBlogArticles200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListBlogComments200Response':
      return ListBlogComments200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListConsents200Response':
      return ListConsents200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListExercises200Response':
      return ListExercises200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListFaq200ResponseInner':
      return ListFaq200ResponseInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListFaq200ResponseInnerItemsInner':
      return ListFaq200ResponseInnerItemsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ListInsights200Response':
      return ListInsights200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListMeals200Response':
      return ListMeals200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListNotifications200Response':
      return ListNotifications200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ListPayments200Response':
      return ListPayments200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListPlants200Response':
      return ListPlants200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListPointEvents200Response':
      return ListPointEvents200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListRecipes200Response':
      return ListRecipes200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ListSocialAccounts200ResponseInner':
      return ListSocialAccounts200ResponseInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ListWorkouts200Response':
      return ListWorkouts200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Locale':
    case 'LoginRequest':
      return LoginRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LogoutRequest':
      return LogoutRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarkNotificationsRead200Response':
      return MarkNotificationsRead200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MarkNotificationsReadRequest':
      return MarkNotificationsReadRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MarketingAnnouncement':
      return MarketingAnnouncement.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingAsset':
      return MarketingAsset.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingAssetCheckReport':
      return MarketingAssetCheckReport.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingAssetInput':
      return MarketingAssetInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingAssetKind':
    case 'MarketingAssetStatus':
    case 'MarketingAssetStoryboardInner':
      return MarketingAssetStoryboardInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MarketingDecision':
      return MarketingDecision.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingFreeze':
      return MarketingFreeze.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingLevel':
    case 'MarketingListening':
      return MarketingListening.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingListeningReportsInner':
      return MarketingListeningReportsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MarketingListeningSurvey90d':
      return MarketingListeningSurvey90d.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingMoment':
      return MarketingMoment.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingMomentInput':
      return MarketingMomentInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingMomentKind':
    case 'MarketingMomentPatch':
      return MarketingMomentPatch.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingOverview':
      return MarketingOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingOverviewFunnel':
      return MarketingOverviewFunnel.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingOverviewRetention':
      return MarketingOverviewRetention.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingOverviewSourcesInner':
      return MarketingOverviewSourcesInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'MarketingPublication':
      return MarketingPublication.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingPublicationInput':
      return MarketingPublicationInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MarketingTemplate':
      return MarketingTemplate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Me':
      return Me.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MePreferences':
      return MePreferences.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MeProfile':
      return MeProfile.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Meal':
      return Meal.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MealInput':
      return MealInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MealItemInput':
      return MealItemInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MealType':
    case 'MealUpdate':
      return MealUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MealVerification':
      return MealVerification.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MealWriteResult':
      return MealWriteResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Media':
      return Media.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MediaSubtitlesInner':
      return MediaSubtitlesInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MergeActivityRequest':
      return MergeActivityRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MergeSuggestion':
      return MergeSuggestion.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Money':
      return Money.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Notification':
      return Notification.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'NotificationPreferences':
      return NotificationPreferences.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'NotificationPreferencesCategories':
      return NotificationPreferencesCategories.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'NotificationPreferencesMealReminderTimes':
      return NotificationPreferencesMealReminderTimes.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Nutrients':
      return Nutrients.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'OnboardingProfile':
      return OnboardingProfile.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PageMeta':
      return PageMeta.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Participation':
      return Participation.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ParticipationDaysInner':
      return ParticipationDaysInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Partner':
      return Partner.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PartnerDashboard':
      return PartnerDashboard.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PartnerInput':
      return PartnerInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PartnerKind':
    case 'PartnerPatch':
      return PartnerPatch.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PartnerStage':
    case 'Payment':
      return Payment.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PayrollStatementStatus':
    case 'PhotoAnalysisInput':
      return PhotoAnalysisInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanCatalog':
      return PlanCatalog.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PlanCatalogComparisonInner':
      return PlanCatalogComparisonInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanCatalogPlansInner':
      return PlanCatalogPlansInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanCatalogPlansInnerStoreProductIds':
      return PlanCatalogPlansInnerStoreProductIds.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PlanCatalogWebCheckout':
      return PlanCatalogWebCheckout.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlanTier':
    case 'PlantDetail':
      return PlantDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PlantDetailAllOfContraindications':
      return PlantDetailAllOfContraindications.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PlantSummary':
      return PlantSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PointEvent':
      return PointEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PreventionOverview':
      return PreventionOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Problem':
      return Problem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ProblemErrorsValueInner':
      return ProblemErrorsValueInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProfileUpdate':
      return ProfileUpdate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgramDayView':
      return ProgramDayView.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgramDayViewTasksInner':
      return ProgramDayViewTasksInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgramDetail':
      return ProgramDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgramDetailAllOfRewards':
      return ProgramDetailAllOfRewards.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgramSummary':
      return ProgramSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgramToday':
      return ProgramToday.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Progress':
      return Progress.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ProgressSeriesInner':
      return ProgressSeriesInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProgressSummaryLast7Inner':
      return ProgressSummaryLast7Inner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PromoCode':
      return PromoCode.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PublicationChannel':
    case 'PutAnalysisFeedback200Response':
      return PutAnalysisFeedback200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Quota':
      return Quota.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'QuotaRule':
      return QuotaRule.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RecipeDetail':
      return RecipeDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RecipeDetailAllOfIngredients':
      return RecipeDetailAllOfIngredients.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RecipeDetailAllOfSteps':
      return RecipeDetailAllOfSteps.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecipeSummary':
      return RecipeSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReferralOverview':
      return ReferralOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReferralOverviewRefereesInner':
      return ReferralOverviewRefereesInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RefreshTokenRequest':
      return RefreshTokenRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterPushDeviceRequest':
      return RegisterPushDeviceRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterRequest':
      return RegisterRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReplyMyTicketRequest':
      return ReplyMyTicketRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportBlogCommentRequest':
      return ReportBlogCommentRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RequestAccountDeletion200Response':
      return RequestAccountDeletion200Response.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RequestAccountDeletionRequest':
      return RequestAccountDeletionRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'RequestDeletionByEmailRequest':
      return RequestDeletionByEmailRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ResetPasswordRequest':
      return ResetPasswordRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RestorePurchasesRequest':
      return RestorePurchasesRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RetentionCaseRow':
      return RetentionCaseRow.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RetentionOffer':
      return RetentionOffer.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RetentionOfferKind':
    case 'RetentionOfferOffer':
      return RetentionOfferOffer.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RewardDelta':
      return RewardDelta.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RewardsOverview':
      return RewardsOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RewardsSummary':
      return RewardsSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RuleDef':
      return RuleDef.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SearchCities200Response':
      return SearchCities200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SearchDishes200Response':
      return SearchDishes200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SearchFoods200Response':
      return SearchFoods200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Segment':
      return Segment.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SelectAnalysisDishRequest':
      return SelectAnalysisDishRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Session':
      return Session.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SetAvatarRequest':
      return SetAvatarRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SetHealthConnectionRequest':
      return SetHealthConnectionRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Settings':
      return Settings.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SettingsAi':
      return SettingsAi.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SettingsApp':
      return SettingsApp.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SettingsAppStoreUrls':
      return SettingsAppStoreUrls.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsBeta':
      return SettingsBeta.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SettingsBilling':
      return SettingsBilling.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsChallenges':
      return SettingsChallenges.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsFourEyes':
      return SettingsFourEyes.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsNotifications':
      return SettingsNotifications.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsNutrition':
      return SettingsNutrition.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsNutritionMinKcal':
      return SettingsNutritionMinKcal.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsReferral':
      return SettingsReferral.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SettingsTrial':
      return SettingsTrial.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Sex':
    case 'SocialAuthRequest':
      return SocialAuthRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StaffAuthResult':
      return StaffAuthResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StaffMember':
      return StaffMember.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StaffRole':
    case 'StepUpMfa200Response':
      return StepUpMfa200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'StepUpMfaRequest':
      return StepUpMfaRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SubscriptionState':
      return SubscriptionState.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SubscriptionStateSubscription':
      return SubscriptionStateSubscription.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'SubscriptionStatus':
    case 'SurveyInput':
      return SurveyInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SyncHealth200Response':
      return SyncHealth200Response.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Targets':
      return Targets.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TextAnalysisInput':
      return TextAnalysisInput.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TicketCategory':
    case 'TicketDetail':
      return TicketDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TicketDetailAllOfMessages':
      return TicketDetailAllOfMessages.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TicketInput':
      return TicketInput.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TicketInputMeta':
      return TicketInputMeta.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TicketStatus':
    case 'TicketSummary':
      return TicketSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Tokens':
      return Tokens.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TrackedLink':
      return TrackedLink.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UnsubscribePartnerRequest':
      return UnsubscribePartnerRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateBlogCommentRequest':
      return UpdateBlogCommentRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateConsentsRequest':
      return UpdateConsentsRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateUserTipRequest':
      return UpdateUserTipRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UploadTicket':
      return UploadTicket.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UserBadge':
      return UserBadge.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UserTip':
      return UserTip.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'VerifiedDish':
      return VerifiedDish.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'VerifyEmailRequest':
      return VerifyEmailRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'VerifyMfaRequest':
      return VerifyMfaRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'VerifyStorePurchaseRequest':
      return VerifyStorePurchaseRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Water':
      return Water.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'WeekDay':
      return WeekDay.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'WeeklyCard':
      return WeeklyCard.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'WeightOverview':
      return WeightOverview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'WeightOverviewSeriesInner':
      return WeightOverviewSeriesInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'WorkoutDetail':
      return WorkoutDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'WorkoutDetailAllOfSteps':
      return WorkoutDetailAllOfSteps.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'WorkoutSummary':
      return WorkoutSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'YearReview':
      return YearReview.fromJson(value as Map<String, dynamic>) as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
