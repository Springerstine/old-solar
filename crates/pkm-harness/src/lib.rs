//! Week-0 CPU harness.
//!
//! The harness builds synthetic samples only.
//! It computes the effective-ratio formula from Design Spec v0.6, decision D42.
//! It does not load a model.

#![forbid(unsafe_code)]

/// Class of a sample.
/// The harness has no class for personal data.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DataClass {
    Synthetic,
}

/// A text sample the CPU tests can hold.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Sample {
    class: DataClass,
    text: String,
}

impl Sample {
    /// Build a synthetic sample.
    /// The text is whatever the caller passes. Callers must pass synthetic text.
    #[must_use]
    pub fn synthetic(text: impl Into<String>) -> Self {
        Self {
            class: DataClass::Synthetic,
            text: text.into(),
        }
    }

    #[must_use]
    pub fn class(&self) -> DataClass {
        self.class
    }

    #[must_use]
    pub fn text(&self) -> &str {
        &self.text
    }
}

/// Token counts for one prompt.
/// The field names follow Design Spec v0.6, decision D42.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PromptTokens {
    pub original: u64,
    pub codes: u64,
    pub handles: u64,
    pub delimiters: u64,
    pub exact_expanded: u64,
}

impl PromptTokens {
    /// `codes + handles + delimiters + exact_expanded`.
    /// Returns `None` when the sum overflows.
    pub fn denominator(self) -> Option<u64> {
        self.codes
            .checked_add(self.handles)?
            .checked_add(self.delimiters)?
            .checked_add(self.exact_expanded)
    }
}

/// Unreduced ratio `numerator/denominator`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Ratio {
    pub numerator: u64,
    pub denominator: u64,
}

impl Ratio {
    /// Decimal form truncated toward zero to 6 places.
    /// This is not a rounded value.
    #[must_use]
    pub fn truncated_decimal(self) -> String {
        let whole = self.numerator / self.denominator;
        let frac = (self.numerator % self.denominator) * 1_000_000 / self.denominator;
        format!("{whole}.{frac:06}")
    }
}

/// Effective ratio = original / (codes + handles + delimiters + exact text expanded).
///
/// Returns `None` when the denominator is 0 or when the sum overflows.
/// Design Spec v0.6, decision D42.
pub fn effective_ratio(tokens: PromptTokens) -> Option<Ratio> {
    let denominator = tokens.denominator()?;
    if denominator == 0 {
        None
    } else {
        Some(Ratio {
            numerator: tokens.original,
            denominator,
        })
    }
}

/// Overhead for `units` memories that each pay `handle_tokens + delimiters_per_unit`.
/// Returns `None` on overflow.
pub fn repeated_overhead(units: u64, handle_tokens: u64, delimiters_per_unit: u64) -> Option<u64> {
    let per_unit = handle_tokens.checked_add(delimiters_per_unit)?;
    units.checked_mul(per_unit)
}

/// Worked examples from Design Spec v0.6.
/// Handle sizes in the spec are estimates. The ratios are computed from those inputs.
pub fn spec_example_report() -> Result<String, &'static str> {
    let mut lines = Vec::new();
    lines.push(
        "Design Spec v0.6, D42. Handle sizes are estimates in the spec. Ratios are computed."
            .to_string(),
    );
    lines.push(
        "Per-leaf 64x fails by arithmetic in the spec (computed). The gate unit is one prompt."
            .to_string(),
    );

    push_ratio(
        &mut lines,
        "leaf, full-hash handle 15 (estimate), 16 codes, 4 delimiters",
        PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 15,
            delimiters: 4,
            exact_expanded: 0,
        },
    )?;
    push_ratio(
        &mut lines,
        "leaf, full-hash handle 25 (estimate), 16 codes, 4 delimiters",
        PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 25,
            delimiters: 4,
            exact_expanded: 0,
        },
    )?;
    lines.push("The spec summarizes those two leaf ratios as 23-29x (computed).".to_string());

    push_ratio(
        &mut lines,
        "leaf, learned handle 1 (estimate), 16 codes, 4 delimiters",
        PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 1,
            delimiters: 4,
            exact_expanded: 0,
        },
    )?;
    push_ratio(
        &mut lines,
        "leaf, learned handle 2 (estimate), 16 codes, 4 delimiters",
        PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 2,
            delimiters: 4,
            exact_expanded: 0,
        },
    )?;
    lines.push("The spec summarizes those two leaf ratios as 47-49x (computed).".to_string());

    let original = 4u64
        .checked_mul(16_384)
        .ok_or("document token count overflow")?;
    if original != 65_536 || original % 64 != 0 {
        return Err("the spec budget case is no longer exact");
    }
    let budget = original / 64;
    lines.push(format!(
        "four documents of 16384 tokens: original {original}, 64x budget {budget} (computed)"
    ));

    for (label, handle_tokens) in [
        ("full-hash handle 15 (estimate)", 15u64),
        ("full-hash handle 25 (estimate)", 25u64),
        ("learned handle 1 (estimate)", 1u64),
        ("learned handle 2 (estimate)", 2u64),
    ] {
        let overhead = repeated_overhead(4, handle_tokens, 4).ok_or("overhead overflow")?;
        let codes_at_most = budget.checked_sub(overhead).ok_or("codes under 0")?;
        push_ratio(
            &mut lines,
            &format!("{label}: overhead {overhead}, codes at most {codes_at_most}"),
            PromptTokens {
                original,
                codes: codes_at_most,
                handles: 0,
                delimiters: 0,
                exact_expanded: 0,
            },
        )?;
    }
    lines.push("The spec calls the full-hash code ratios about 69-72x (computed).".to_string());
    lines
        .push("The spec calls the learned-handle code ratios about 65-66x (computed).".to_string());
    lines.push(
        "Those code-ratio lines set handles, delimiters, and exact text to 0 so the denominator is the code budget."
            .to_string(),
    );
    Ok(lines.join("\n"))
}

fn push_ratio(
    lines: &mut Vec<String>,
    label: &str,
    tokens: PromptTokens,
) -> Result<(), &'static str> {
    let ratio = effective_ratio(tokens).ok_or("ratio is undefined")?;
    lines.push(format!(
        "{label}: {num}/{den} truncated {dec}",
        num = ratio.numerator,
        den = ratio.denominator,
        dec = ratio.truncated_decimal(),
    ));
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{
        effective_ratio, repeated_overhead, spec_example_report, DataClass, PromptTokens, Sample,
    };

    fn less(left_num: u64, left_den: u64, right_num: u64, right_den: u64) -> bool {
        u128::from(left_num) * u128::from(right_den) < u128::from(right_num) * u128::from(left_den)
    }

    #[test]
    fn synthetic_sample_keeps_its_class_and_text() {
        let sample = Sample::synthetic("SYNTHETIC-NOTE-0001 A blue pump is off.");
        assert_eq!(sample.class(), DataClass::Synthetic);
        assert_eq!(sample.text(), "SYNTHETIC-NOTE-0001 A blue pump is off.");
        match sample.class() {
            DataClass::Synthetic => {}
        }
    }

    #[test]
    fn zero_denominator_has_no_ratio() {
        let ratio = effective_ratio(PromptTokens {
            original: 1_024,
            codes: 0,
            handles: 0,
            delimiters: 0,
            exact_expanded: 0,
        });
        assert!(ratio.is_none());
    }

    #[test]
    fn leaf_full_hash_fraction_is_exact() {
        let ratio = effective_ratio(PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 15,
            delimiters: 4,
            exact_expanded: 0,
        })
        .expect("denominator is 35");
        assert_eq!((ratio.numerator, ratio.denominator), (1_024, 35));
        assert_eq!(ratio.truncated_decimal(), "29.257142");
    }

    #[test]
    fn exact_text_lowers_the_ratio() {
        let base = effective_ratio(PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 15,
            delimiters: 4,
            exact_expanded: 0,
        })
        .expect("base ratio");
        let expanded = effective_ratio(PromptTokens {
            original: 1_024,
            codes: 16,
            handles: 15,
            delimiters: 4,
            exact_expanded: 100,
        })
        .expect("expanded ratio");
        assert!(less(
            expanded.numerator,
            expanded.denominator,
            base.numerator,
            base.denominator
        ));
    }

    #[test]
    fn spec_overhead_matches_the_published_arithmetic() {
        assert_eq!(repeated_overhead(4, 15, 4), Some(76));
        assert_eq!(repeated_overhead(4, 25, 4), Some(116));
        assert_eq!(repeated_overhead(4, 1, 4), Some(20));
        assert_eq!(repeated_overhead(4, 2, 4), Some(24));
    }

    #[test]
    fn spec_report_contains_the_computed_fractions() {
        let report = spec_example_report().expect("report");
        for needle in [
            "1024/35",
            "1024/45",
            "1024/21",
            "1024/22",
            "65536/948",
            "65536/908",
            "65536/1004",
            "65536/1000",
            "23-29x (computed)",
            "47-49x (computed)",
            "69-72x (computed)",
            "65-66x (computed)",
        ] {
            assert!(report.contains(needle), "missing {needle}");
        }
    }
}
