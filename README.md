# Heavy Construction

A building game made in Godot, where gravity comes from what you build.

You start on a tiny planet. When you run out of space, you build up, and you keep building until the construction itself is a planet, or a spaceship. The building material is so dense that it has its own gravity, so every floor you add changes how strong "down" is, and sometimes which way it points.

> **Status: just started.** There is nothing to play yet. The first goal is a flat platform you can walk on with normal gravity.

## The idea

- **Gravity you can shape.** Gravity is worked out from the dense material around you. Build lopsided, leave gaps in a layer or hang a platform far from the centre, and you can get weak gravity, no gravity, or floors you walk on upside down.
- **Close to real physics.** The only made-up part is the material: dense enough to give a tiny planet Earth-like gravity, and stable enough to hold together.
- **Two ways to build.** Whole layers wrapped around the planet for building big, and custom building for everything else.
- **It can travel.** The planet is also a spaceship. That comes much later.

## Plan

- [x] A flat platform with normal gravity, a player that walks, and a camera that follows
- [ ] A pause menu with settings
- [ ] A small round planet you can walk all the way around
- [ ] Layers around the planet, with gravity calculated from them
- [ ] A tool that repeats one section around a whole layer
- [ ] Custom building
- [ ] Space travel

The design notes, decisions and progress are in [project_guide.md](project_guide.md).

## Running it

1. Install [Godot 4.7](https://godotengine.org/).
2. In Godot's Project Manager, choose **Import** and select `project.godot` from this folder.
3. Press **F5** to run.

## Made with AI assistance

I'm designing and building this game myself, with Claude (an AI assistant by Anthropic) as a helper. It explains how Godot and 3D work, reviews my code, writes some parts when we agree on it, and keeps the documentation up to date. The commit messages say who wrote what.

## Credits

Made with [Godot Engine](https://godotengine.org/) (MIT license, see [godotengine.org/license](https://godotengine.org/license)).

## License

My code and art are under the [Prosperity Public License 3.0.0](LICENSE.md):

- **Free for noncommercial use:** personal projects, hobbies, study, and noncommercial organisations such as charities and schools.
- **Commercial use:** a free 30-day trial. After that, a commercial licence is needed.

**Also allowed, no need to ask** (see [PERMISSIONS.md](PERMISSIONS.md)):

- Any kind of teaching or education, including at schools that charge fees and in paid courses.
- Showing or covering the project in videos or streams that earn money, such as on YouTube.

**Contact me for a commercial licence:** duncan.louw4@gmail.com
