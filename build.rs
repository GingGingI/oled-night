fn main() {
    let out = std::env::var("OUT_DIR").unwrap();
    let obj = format!("{out}/labels.o");
    assert!(
        std::process::Command::new("clang")
            .args(["-fobjc-arc", "-c", "labels.m", "-o", &obj])
            .status()
            .unwrap()
            .success()
    );
    println!("cargo:rustc-link-arg={obj}");
    println!("cargo:rerun-if-changed=labels.m");
}
