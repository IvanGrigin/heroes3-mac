/*
 * TextTextureCache.h, part of VCMI engine
 *
 * Authors: listed in file AUTHORS in main folder
 *
 * License: GNU General Public License v2.0 or later
 * Full text of license available in license.txt file, in main folder
 *
 */
#pragma once

#include "lib/Point.h"
#include "gui/TextAlignment.h"

class SDLImageShared;
enum EFonts : int8_t;

/// Rendered string and its text box size, both in scaled pixels
struct CachedText
{
	/// Null if the string could not be produced
	std::shared_ptr<SDLImageShared> image;
	/// Text box size, without the padding around it
	Point size;
};

/// Rendered strings kept as images so they can be drawn onto a GPU layer - the font stack
/// writes glyphs into a surface, which a render target cannot accept. Glyphs are rendered in
/// white and tinted with SDL_SetTextureColorMod at draw time, same as any other sprite, so the
/// same cached texture serves every color a string is drawn in.
class TextTextureCache
{
	struct Key
	{
		int font;
		std::string text;

		auto operator<=>(const Key & other) const = default;
	};

	struct Entry
	{
		Key key;
		CachedText text;
	};

	/// Most recently used first, so the tail is what gets dropped
	std::list<Entry> order;
	std::map<Key, std::list<Entry>::iterator> entries;

public:
	/// The image is white and padded by getPadding() on every side, the text box starts at the padding
	CachedText getText(EFonts font, const std::string & text);

	/// Drops every cached string, e.g. once the fonts they were rendered with are replaced
	void clear();

	/// Margin around the text inside a cached image, in scaled pixels. Covers the outline
	/// and shadow passes, which are drawn beyond the text box.
	static Point getPadding();

	/// Offset from the requested position to the text box's top left, in scaled pixels
	static Point getAlignmentOffset(ETextAlignment alignment, const Point & size);
};
