import pkg/[nimib, nimiSlides]

nbInit(theme = revealTheme)
setSlidesTheme Black

slide:
  bigText:
    "Nim for Desktop Linux"
  nbText:
    "Trayambak Rai — xTrayambak"

slide:
  slide:
    bigText:
      "Why?"

    nbText:
      "To cut to the chase, Nim's ecosystem for Wayland and the modern Linux ecosystem has been spotty at best."

  slide:
    nbText:
      "Nim has on-par X11 clients support with various packages, but the same cannot be said for Wayland, atleast not before what we'll be discussing."

    nbText:
      "For writing Wayland clients in Nim, the only viable option thus far has been to use a C/C++ framework that handled talking to the compositor (like Qt or GTK)."
    nbText:
      "That obviously came with its own problems, especially for apps that wish to be lightweight and don't want to pull an entire monolithic framework along with them."

  slide:
    nbText:
      "Another solution was to use something like GLFW or SDL 3, which natively support Wayland backends."
    nbText:
      "But again, these libraries are written in C. They were never meant to feel like idiomatic Nim libraries. As a result, using either feels incredibly clunky and foreign with Nim. Aggressive amounts of wrapping and abstraction could probably alleviate some of this, but I reckoned that there was a better path."

  slide:
    bigText:
      "Writing a decent Nim Wayland ecosystem, for dummies."
    nbText:
      "At its heart, Wayland is a wire protocol for transferring data between clients and the compositor. A client is not to be conflated with a window! A client can own multiple windows (or in this case, XDG surfaces)."

    nbText:
      "Unlike X11, there is no display server. The compositor acts like your display server, and you issue requests to it and it also gives back data to you over the connection that you establish with it."

  slide:
    nbText:
      "As such, the first objective to writing a Wayland-compatible windowing library is to get access to libwayland in Nim. This library is split into the client portion for clients, and the server portion for compositors."

  slide:
    bigText:
      "nayland"

    nbText:
      "Nayland is a project that provides high-level, ORC-integrated wrappers for low-level C libwayland primitives, as well as different Wayland protocols' client-side code."

  slide:
    nbText:
      "It is the core of this project. Its primary and exclusive job is to take the C-isms of libwayland, and to wrap them in a more Nim-ic fashion."

  slide:
    column:
      column:
        nbImage("assets/libwayland-nim.jpg")

    nbText:
      "For context, I can't even fit all the C-equivalent code for the above lines here. It's a huge web of handling events that ultimately lead to the registry being populated. Only then can you check if the interface is available!"

  slide:
    bigText:
      "Are we Wayland yet?"
    nbText:
      "So far, Nayland provides high-level wrappers for the following protocols"

    nbText:
      "• Wayland Core (required to even talk to the compositor!)"
    nbText:
      "• XDG Shell (required to create windows!)"
    nbText:
      "• Fractional Scale (sharp rendering on different outputs)"

  slide:
    nbText:
      "• XDG Decoration (server-side window decoration)"
    nbText:
      "• System Bell (foreground sounds)"
    nbText:
      "• Idle Inhibit (preventing the user's session from going into sleep from idling)"
    nbText:
      "• Layer Shell (creating desktop widgets like status bars, application launchers, etc.)"

  slide:
    nbText:
      "• Cursor Shape (changing the cursor's icon, like loading/default/pointer, etc.)"
    nbText:
      "• Tablet (interacting with the user's tablet devices)"
    nbText:
      "• Presentation Time (if your app shows videos, this helps ensure the audio does not desynchronize from the video)"

  slide:
    nbText:
      "• Content Type Hints (letting the compositor apply optimizations to either save battery life or maximize performance depending on what your app does)"
    nbText:
      "• Tearing Control (disabling V-Sync for your app's rendering for low-latency rendering)"
    nbText:
      "• Linux DMA-BUF (interacting with VRAM directly, allowing for hardware-accelerated video recorders and more)"
    nbText:
      "• KWin Blur (miscellaneous KDE protocol for blurring surfaces)"

  slide:
    bigText:
      "wrapgen"
    nbText:
      "wrapgen has played a crucial role in Nayland's ability to have high-level wrappers for so many protocols."

  slide:
    nbText:
      "It's a tool written in Nim (duh!) that parses protocol XML files and generates client-side protocol wrappers that are fully integrated with ORC when required, and also automatically wrap low-level libwayland objects into high-level refcounted types. It's like our very own little wayland-scanner."
    nbText:
      "It's not fully automated, but it's ~95% of the way there. The only part requiring human intervention is resolving imports, but that's it. It's some 680 odd lines of Nim, but it's generated thousands of lines of code for Nayland, that would've taken weeks to write by hand otherwise, if not more."

  slide:
    bigText:
      "But..."
    nbText:
      "A Wayland client library isn't enough to write programs for Wayland intuitively."

  slide:
    nbText:
      "There are plenty of luxuries that libraries like GLFW, SDL and others afford you that Nayland just doesn't handle on its own."
    nbText:
      "• Allocating memory buffers for CPU rendering and sharing them with the compositor (a massive pain!)"
    nbText:
      "• Initializing an OpenGL ES context and passing it to you for rendering"
    nbText:
      "• Handling input events in a standardized way"

  slide:
    bigText:
      "Hello, Surfer!"
    nbText:
      "Surfer is a high-level, minimal, yet heavily opinionated windowing library written in Nim. It was built from the ground up with Wayland in mind."

  slide:
    nbText:
      "Surfer's primary design goals are:"
    nbText:
      "• Do one thing, and do it decently: that being windowing on Wayland."
    nbText:
      "• Don't own the program's event loop, neither make any assumptions about it."

  slide:
    column:
      column:
        nbImage("assets/surfer1.jpg")

    nbText:
      "Here's a basic EGL program written with Surfer."

  slide:
    bigText:
      "What can it do so far?"
    nbText:
      "• CPU rendering. Plug in Pixie, Cairo, or any CPU renderer into it!"
    nbText:
      "• Handling keyboard events. Surfer also maintains an internal timer to handle repeat events that respect the compositor's repeat rate hint, so that your program behaves identically to any other well-written client."

  slide:
    nbText:
      "• OpenGL ES rendering. Surfer initializes and hands you over a fully initialized GLES context, as one would expect."
    nbText:
      "• Client-side Decoration & Server-side Decoration"
    nbText:
      "• Cursor shaping support"
    nbText:
      "• Tearing control for low-latency rendering"
    nbText:
      "• Layer Shell support. I'll elaborate more on this now!"

  slide:
    bigText:
      "Creating desktop widgets with Surfer"

    nbText:
      "Surfer also allows one to utilize the wlr-layer-shell protocol to create desktop widgets on both desktop environments like KDE Plasma, as well as compositors like Sway, Hyprland, Niri, etc."

  slide:
    column:
      column:
        nbImage("assets/layershell.jpg")

  slide:
    bigText:
      "ybus"
    nbText:
      "A pure-Nim D-Bus client"

  slide:
    nbText:
      "ybus is an implementation of the D-Bus wire protocol and also provides helpers for SASL authentication and a synchronous UNIX sockets-based client. It also features a tool to generate Nim bindings via interface introspection."
    nbText:
      "It also implements D-Bus variant parsing."

  slide:
    nbText:
      "The core of ybus, i.e the wire protocol parser and emitter is written in pure Nim."
    nbText:
      "All side effects are kept in \"isolation\" in the client layers."

  slide:
    column:
      column:
        nbImage "assets/ybus1.jpg"

  slide:
    bigText:
      "bindgen"
    nbText:
      "bindgen is a tool to generate high-level Nim bindings using ybus."
    nbText:
      "A nice feature of it is that it can use service introspection on live services (if supported) to pull their protocol XML directly via a method call."

  slide:
    column:
      column:
        nbImage "assets/ybus-bindgen.jpg"

  slide:
    nbText:
      "A fair warning though, ybus is still an immature project. It works, but it still needs a lot of improvement. All contributions are welcome!"

  slide:
    bigText:
      "Are these actually usable?"
    nbText:
      "Well, yes..."

  slide:
    bigText:
      "nitty"
    nbText:
      "Nitty is a GPU-accelerated terminal emulator written in Nim. It uses libvterm and Surfer."

  slide:
    nbText:
      "It started off as a CPU-rendered terminal using Pixie, but quickly outgrew that due to its limitations. It now uses NanoVG for all rendering."
    nbText:
      "It has TOML configuration, can run basically every terminal program fine, and is fast and light-ish."

  slide:
    nbText:
      "All of the slides you've seen with Nim code samples are actually of Neovim, rendered by Nitty!"

    nbText:
      "Surfer and Nayland originally started as the windowing layer for Nitty, but were eventually both ripped out and placed into two separate packages. Nitty's need to read from pseudoterminal file descriptors is partially what lead to Surfer's design of not owning the event loop!"

  slide:
    nbText:
      "Nowadays, Nitty also uses ybus for its notifications API."
    nbText:
      "It also uses Surfer's layer-shell interface to allow users to embed it as a desktop widget. For instance, you can use it to run cmatrix as your wallpaper."

  slide:
    column:
      column:
        nbImage "assets/nitty-hackerman.jpg"

  slide:
    bigText:
      "Thank you!"
    nbText:
      "I would've loved to talk about more stuff I've been working on, but I'm afraid it would be too off-topic for my general presentation here. With the Surfer and Nayland libraries, I hope we can attract more programmers to write Nim. Maybe, one day, we can present a viable alternative to Rust/C++ to them for Wayland. :^)"
    nbText:
      "Adios!"

nbSave()
