# rails-design-system — variant → Tailwind class maps for the UI partials.
#
# This is the Ruby equivalent of class-variance-authority: each primitive has a
# frozen base string plus variant/size maps, composed with Rails' built-in
# `class_names` helper (no clsx / tailwind-merge needed). The `app/views/ui/`
# partials call these so markup stays declarative and styling lives in one place.
#
# Rebrand via the design tokens in your Tailwind entry CSS — these classes
# reference semantic utilities (bg-accent, text-ink-display, border-hairline),
# so changing a token re-skins every primitive without touching this file.
module UiHelper
  # ---- Button -------------------------------------------------------------
  BUTTON_BASE = "inline-flex items-center justify-center gap-2 rounded-md font-medium " \
                "transition-colors focus-visible:outline-none focus-visible:ring-2 " \
                "focus-visible:ring-accent focus-visible:ring-offset-2 focus-visible:ring-offset-page " \
                "disabled:opacity-50 disabled:pointer-events-none select-none cursor-pointer".freeze

  BUTTON_VARIANTS = {
    primary:   "bg-accent text-white hover:bg-accent-darker",
    secondary: "bg-surface text-ink-display border border-hairline hover:bg-hairline",
    ghost:     "bg-transparent text-ink-body hover:bg-surface",
    danger:    "bg-red-600 text-white hover:bg-red-700",
    link:      "bg-transparent text-accent hover:text-accent-darker underline underline-offset-2 px-0"
  }.freeze

  BUTTON_SIZES = {
    sm: "h-8 px-3 text-sm",
    md: "h-10 px-4 text-sm",
    lg: "h-12 px-6 text-base"
  }.freeze

  def ui_button_classes(variant: :primary, size: :md, extra: nil)
    class_names(
      BUTTON_BASE,
      BUTTON_VARIANTS.fetch(variant.to_sym),
      (BUTTON_SIZES.fetch(size.to_sym) unless variant.to_sym == :link),
      extra
    )
  end

  # ---- Badge --------------------------------------------------------------
  BADGE_BASE = "inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-medium".freeze

  BADGE_VARIANTS = {
    neutral: "bg-surface text-ink-muted border border-hairline",
    accent:  "bg-accent-faded text-accent-darker",
    signal:  "bg-signal-faded text-signal-darker",
    success: "bg-green-50 text-green-700 dark:bg-green-950 dark:text-green-300",
    danger:  "bg-red-50 text-red-700 dark:bg-red-950 dark:text-red-300"
  }.freeze

  def ui_badge_classes(variant: :neutral, extra: nil)
    class_names(BADGE_BASE, BADGE_VARIANTS.fetch(variant.to_sym), extra)
  end

  # ---- Form field (input / textarea / select) ----------------------------
  FIELD_BASE = "block w-full rounded-md bg-page text-ink-body placeholder:text-ink-muted " \
               "border border-hairline px-3 py-2 text-sm transition-colors " \
               "focus:border-accent focus:outline-none focus:ring-1 focus:ring-accent " \
               "disabled:opacity-50 disabled:bg-surface".freeze

  def ui_field_classes(extra: nil)
    class_names(FIELD_BASE, extra)
  end

  # ---- Label --------------------------------------------------------------
  LABEL_BASE = "block text-sm font-medium text-ink-display mb-1".freeze

  def ui_label_classes(extra: nil)
    class_names(LABEL_BASE, extra)
  end

  # ---- Callout ------------------------------------------------------------
  CALLOUT_BASE = "rounded-lg border p-4 text-sm".freeze

  CALLOUT_VARIANTS = {
    info:    "bg-accent-faded border-accent/30 text-ink-body",
    signal:  "bg-signal-faded border-signal/40 text-ink-body",
    success: "bg-green-50 border-green-200 text-green-900 dark:bg-green-950 dark:border-green-900 dark:text-green-200",
    danger:  "bg-red-50 border-red-200 text-red-900 dark:bg-red-950 dark:border-red-900 dark:text-red-200"
  }.freeze

  def ui_callout_classes(variant: :info, extra: nil)
    class_names(CALLOUT_BASE, CALLOUT_VARIANTS.fetch(variant.to_sym), extra)
  end
end
