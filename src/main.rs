use raw_window_handle::{HasWindowHandle, RawWindowHandle};
unsafe extern "C" {
    fn add_labels(view: *mut std::ffi::c_void);
    fn show_error();
}
use gpui::{prelude::*, *};
use std::{env, os::unix::process::CommandExt, process::Command};

struct Launcher {
    focus: FocusHandle,
}
impl Launcher {
    fn start(&mut self, cx: &mut Context<Self>) {
        let path = env::current_exe().unwrap().with_file_name("NightScreen");
        let mut command = Command::new(path);
        if env::args().any(|s| s == "--check") {
            command.arg("--check");
        }
        let err = command.exec();
        eprintln!("{err}");
        unsafe { show_error() };
        cx.notify();
    }
}
fn star(x: f32, y: f32, r: f32) -> Div {
    div()
        .absolute()
        .left(px(x))
        .top(px(y))
        .size(px(r))
        .rounded_full()
        .bg(rgb(0x9cbbfc))
}
impl Render for Launcher {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let bg = rgb(0x101426);
        div()
            .size_full()
            .flex()
            .flex_col()
            .items_center()
            .bg(bg)
            .font_family("Apple SD Gothic Neo")
            .text_color(rgb(0xf5f7ff))
            .track_focus(&self.focus)
            .on_key_down(cx.listener(|this, e: &KeyDownEvent, _, cx| {
                let key = &e.keystroke;
                if key.key == "escape"
                    || (key.modifiers.platform && matches!(key.key.as_str(), "w" | "q"))
                {
                    cx.quit();
                } else if key.key == "enter" && !e.is_held {
                    this.start(cx);
                }
            }))
            .child(
                div()
                    .mt(px(42.))
                    .relative()
                    .w(px(170.))
                    .h(px(76.))
                    .child(
                        div()
                            .absolute()
                            .left(px(52.))
                            .top(px(7.))
                            .size(px(64.))
                            .rounded_full()
                            .bg(rgb(0xc2d7ff)),
                    )
                    .child(
                        div()
                            .absolute()
                            .left(px(69.))
                            .top(px(-2.))
                            .size(px(57.))
                            .rounded_full()
                            .bg(bg),
                    )
                    .child(star(101., 21., 6.))
                    .child(star(23., 36., 3.))
                    .child(star(137., 46., 4.))
                    .child(star(121., 12., 2.))
                    .child(star(42., 10., 2.)),
            )
            .child(
                div()
                    .id("start")
                    .mt(px(98.))
                    .w(px(326.))
                    .h(px(46.))
                    .rounded(px(12.))
                    .flex()
                    .items_center()
                    .justify_center()
                    .bg(rgb(0xb3ccff))
                    .text_color(rgb(0x101831))
                    .text_size(px(16.))
                    .font_weight(FontWeight::SEMIBOLD)
                    .cursor_pointer()
                    .hover(|s| s.bg(rgb(0xc7dbff)))
                    .active(|s| s.bg(rgb(0x92b3fa)))
                    .on_click(cx.listener(|this, _, _, cx| this.start(cx))),
            )
    }
}
fn main() {
    Application::new().run(|cx| {
        cx.on_window_closed(|cx| {
            if cx.windows().is_empty() {
                cx.quit()
            }
        })
        .detach();
        let bounds = Bounds::centered(None, size(px(408.), px(332.)), cx);
        cx.open_window(
            WindowOptions {
                window_bounds: Some(WindowBounds::Windowed(bounds)),
                titlebar: Some(TitlebarOptions {
                    appears_transparent: true,
                    title: Some("OLED Night".into()),
                    ..Default::default()
                }),
                is_resizable: false,
                ..Default::default()
            },
            |window, cx| {
                cx.new(|cx| {
                    if let RawWindowHandle::AppKit(h) =
                        HasWindowHandle::window_handle(window).unwrap().as_raw()
                    {
                        unsafe { add_labels(h.ns_view.as_ptr()) }
                    }
                    let focus = cx.focus_handle();
                    focus.focus(window);
                    Launcher { focus }
                })
            },
        )
        .unwrap();
        cx.activate(true);
    });
}
