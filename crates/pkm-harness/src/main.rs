//! Print the D42 effective ratio for token counts you pass in.
//! This program does not load a model.

#![forbid(unsafe_code)]

use pkm_harness::{effective_ratio, spec_example_report, PromptTokens};

fn main() {
    let code = match run() {
        Ok(()) => 0,
        Err(err) => {
            eprintln!("error: {err}");
            eprintln!(
                "usage: pkm-harness spec-examples\n       pkm-harness ratio --original N --codes N --handles N --delimiters N --exact N"
            );
            2
        }
    };
    std::process::exit(code);
}

fn run() -> Result<(), String> {
    let mut args = std::env::args().skip(1);
    let command = args.next().ok_or("missing command")?;
    match command.as_str() {
        "spec-examples" => {
            if args.next().is_some() {
                return Err("spec-examples takes no arguments".to_string());
            }
            let report = spec_example_report().map_err(str::to_string)?;
            println!("{report}");
            Ok(())
        }
        "ratio" => {
            let original = flag(&mut args, "--original")?;
            let codes = flag(&mut args, "--codes")?;
            let handles = flag(&mut args, "--handles")?;
            let delimiters = flag(&mut args, "--delimiters")?;
            let exact = flag(&mut args, "--exact")?;
            if args.next().is_some() {
                return Err("too many arguments".to_string());
            }
            let ratio = effective_ratio(PromptTokens {
                original,
                codes,
                handles,
                delimiters,
                exact_expanded: exact,
            })
            .ok_or("the denominator is 0 or the sum overflowed")?;
            println!(
                "{num}/{den} truncated {dec}",
                num = ratio.numerator,
                den = ratio.denominator,
                dec = ratio.truncated_decimal()
            );
            Ok(())
        }
        other => Err(format!("unknown command {other}")),
    }
}

fn flag(args: &mut impl Iterator<Item = String>, name: &str) -> Result<u64, String> {
    let got = args.next().ok_or_else(|| format!("missing {name}"))?;
    if got != name {
        return Err(format!("expected {name}, found {got}"));
    }
    let raw = args
        .next()
        .ok_or_else(|| format!("missing number after {name}"))?;
    raw.parse::<u64>()
        .map_err(|_| format!("{name} must be a non-negative integer"))
}
