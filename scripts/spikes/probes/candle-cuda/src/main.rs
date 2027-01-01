// D51 probe. Build this on the Windows PC. Do not build it in the CPU tests.
// `Device::new_cuda` is the candle-core 0.11.1 constructor:
// https://docs.rs/crate/candle-core/latest/source/src/device.rs
fn main() {
    match candle_core::Device::new_cuda(0) {
        Ok(device) => {
            println!("cuda-device={device:?}");
        }
        Err(err) => {
            eprintln!("cuda-device-error={err:?}");
            std::process::exit(1);
        }
    }
}
