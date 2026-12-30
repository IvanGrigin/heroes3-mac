/*
 * TextTextureCache.cpp, part of VCMI engine
 *
 * Authors: listed in file AUTHORS in main folder
 *
 * License: GNU General Public License v2.0 or later
 * Full text of license available in license.txt file, in main folder
 *
 */
#include "StdInc.h"
#include "TextTextureCache.h"

#include "SDLImage.h"
#include "SDL_Extensions.h"

#include "GameEngine.h"
#include "IScreenHandler.h"
#include "render/Colors.h"
#include "render/IFont.h"
#include "render/IRenderHandler.h"

#include <SDL3/SDL_surface.h>

/// Comfortably more than a screenful of distinct strings, so nothing in use is evicted
static constexpr size_t cacheSizeLimit = 4096;

Point TextTextureCache::getPadding()
{
	// one scaled pixel is the largest offset of the outline and shadow passes
	return Point(1, 1) * ENGINE->screenHandler().getScalingFactor();
}

Point TextTextureCache::getAlignmentOffset(ETextAlignment alignment, const Point & size)
{
	switch(alignment)
	{
		case ETextAlignment::TOPCENTER:
		case ETextAlignment::CENTER:      return -size / 2;
		case ETextAlignment::BOTTOMRIGHT: return -size;
		default:                          return Point(0, 0);
	}
}

void TextTextureCache::clear()
{
	entries.clear();
	order.clear();
}

CachedText TextTextureCache::getText(EFonts font, const std::string & text)
{
	Key key{ static_cast<int>(font), text };

	auto it = entries.find(key);
	if(it != entries.end())
	{
		order.splice(order.begin(), order, it->second);
		return it->second->text;
	}

	const auto & fontPtr = ENGINE->renderHandler().loadFont(font);
	Point size(fontPtr->getStringWidthScaled(text), fontPtr->getLineHeightScaled());

	if(size.x <= 0 || size.y <= 0)
		return {};

	const Point padding = getPadding();
	SDL_Surface * surface = CSDL_Ext::newSurface(size + padding * 2);
	if(!surface)
		return {};

	// newSurface does not clear its pixels, and the glyphs are blended over what is there
	CSDL_Ext::fillSurface(surface, CSDL_Ext::toSDL(Colors::TRANSPARENCY));

	// rendered white so the same texture can be tinted to any color with SDL_SetTextureColorMod
	fontPtr->renderText(surface, text, Colors::WHITE_TRUE, padding);

	// Blending onto a transparent surface leaves the color multiplied by its alpha, so the image
	// is marked as premultiplied - drawing it as straight alpha would apply the glyph coverage a
	// second time and wash out every antialiased edge.
	// the image takes its own reference, so the surface created here is released again
	CachedText result{ std::make_shared<SDLImageShared>(surface, true), size };
	SDL_DestroySurface(surface);

	order.push_front(Entry{key, result});
	entries[key] = order.begin();

	// Every string held here keeps a GPU texture alive, and the tile text overlay produces a
	// fresh one per tile - so the cache has to have an end, or it grows until the driver
	// runs out of memory.
	while(order.size() > cacheSizeLimit)
	{
		entries.erase(order.back().key);
		order.pop_back();
	}

	return result;
}
