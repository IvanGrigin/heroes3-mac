/*
 * CursorHardware.cpp, part of VCMI engine
 *
 * Authors: listed in file AUTHORS in main folder
 *
 * License: GNU General Public License v2.0 or later
 * Full text of license available in license.txt file, in main folder
 *
 */

#include "StdInc.h"
#include "CursorHardware.h"

#include "GpuResources.h"
#include "SDL_Extensions.h"
#include "SDLImageScaler.h"

#include "GameEngine.h"
#include "IScreenHandler.h"
#include "render/Colors.h"
#include "IImage.h"

#include "lib/CConfigHandler.h"

#include <SDL3/SDL_hints.h>
#include <SDL3/SDL_render.h>
#include <SDL3/SDL_events.h>

namespace
{
// Draws the image at drawScale and resamples it to size. The caller owns the result.
SDL_Surface * renderCursorSurface(const IImage & image, int drawScale, const Point & size)
{
	auto cursorSurface = CSDL_Ext::newSurface(image.dimensions() * drawScale);
	CSDL_Ext::fillSurface(cursorSurface, CSDL_Ext::toSDL(Colors::TRANSPARENCY));
	image.draw(cursorSurface, Point(0,0), nullptr, drawScale);

	SDLImageScaler scaler(cursorSurface);
	scaler.scaleSurface(size, EScalingAlgorithm::BILINEAR);
	SDL_Surface * result = scaler.acquireResultSurface();

	SDL_DestroySurface(cursorSurface);
	return result;
}
}

CursorHardware::CursorHardware():
	cachedScalePercent(0),
	cachedScalingFactor(0),
	cachedDensity(0),
	cursor(nullptr)
{
#ifdef __APPLE__
	// lets SDL pick the 2x alternate image on Retina; must be set before cursors are created
	SDL_SetHint(SDL_HINT_MOUSE_DPI_SCALE_CURSORS, "1");
#endif
	SDL_HideCursor();
}

CursorHardware::~CursorHardware()
{
	if(cursor)
		SDL_DestroyCursor(cursor);
}

void CursorHardware::setVisible(bool on)
{
	ENGINE->dispatchMainThread([on]()
	{
		if (on)
			SDL_ShowCursor();
		else
			SDL_HideCursor();
	});
}

void CursorHardware::setImage(std::shared_ptr<IImage> image, const Point & pivotOffset)
{
	const int scalingFactor = ENGINE->screenHandler().getScalingFactor();
	const int videoScalingSettings = ENGINE->screenHandler().getInterfaceScalingPercentage();
	const float cursorScalingSettings = settings["video"]["cursorScalingFactor"].Float();
	const int cursorScalingPercent = videoScalingSettings * cursorScalingSettings;
	const float density = std::max(1.0f, SDL_GetWindowPixelDensity(SDL_GetRenderWindow(GpuResources::get().renderer())));

	// same image, hot spot and scale as the current cursor: nothing to rebuild
	if (image == cursorImage && pivotOffset == cachedPivot && cursorScalingPercent == cachedScalePercent && scalingFactor == cachedScalingFactor && density == cachedDensity)
		return;

	cursorImage = image;
	cachedPivot = pivotOffset;
	cachedScalePercent = cursorScalingPercent;
	cachedScalingFactor = scalingFactor;
	cachedDensity = density;

	// the interface scale is in render pixels, while SDL takes the cursor size and hot spot in window points
	const Point cursorDimensionsScaled = image->dimensions() * cursorScalingPercent / 100 / density;
	const Point pivotOffsetScaled = pivotOffset * cursorScalingPercent / 100 / density;

	SDL_Surface * surface = renderCursorSurface(*image, scalingFactor, cursorDimensionsScaled);
#ifdef __APPLE__
	// 2x version for Retina, attached as an alternate image; the surface keeps its own reference
	if (density > 1.0f)
	{
		SDL_Surface * retinaSurface = renderCursorSurface(*image, scalingFactor, cursorDimensionsScaled * 2);
		SDL_AddSurfaceAlternateImage(surface, retinaSurface);
		SDL_DestroySurface(retinaSurface);
	}
#endif
	auto cursorSurface = std::shared_ptr<SDL_Surface>(surface, SDL_DestroySurface);

	// SDL cursor calls are main-thread only; the surface is freed after the task has run
	ENGINE->dispatchMainThread([this, cursorSurface, pivotOffsetScaled]()
	{
		SDL_Cursor * oldCursor = cursor;
		cursor = SDL_CreateColorCursor(cursorSurface.get(), pivotOffsetScaled.x, pivotOffsetScaled.y);

		if (!cursor)
			logGlobal->error("Failed to set cursor! SDL says %s", SDL_GetError());

		SDL_SetCursor(cursor);

		if (oldCursor)
			SDL_DestroyCursor(oldCursor);
	});
}

void CursorHardware::setCursorPosition( const Point & newPos )
{
	//no-op
}

void CursorHardware::render()
{
	//no-op
}

void CursorHardware::update()
{
	//no-op
}
