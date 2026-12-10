<?php

use App\Http\Controllers\SiteController;
use Illuminate\Support\Facades\Route;

// Marketing pages (SEO metadata in config/site.php)
Route::get('/', fn () => app(SiteController::class)->page('home'))->name('home');
Route::get('/features', fn () => app(SiteController::class)->page('features'))->name('features');
Route::get('/how-it-works', fn () => app(SiteController::class)->page('how'))->name('how');
Route::get('/security', fn () => app(SiteController::class)->page('security'))->name('security');
Route::get('/products', fn () => app(SiteController::class)->page('products'))->name('products');
Route::get('/support', fn () => app(SiteController::class)->page('support'))->name('support');
Route::get('/faq', fn () => app(SiteController::class)->page('faq'))->name('faq');
Route::get('/legal', fn () => app(SiteController::class)->page('legal'))->name('legal');
Route::get('/download', [SiteController::class, 'download'])->name('download');
Route::get('/products/{slug}', [SiteController::class, 'product'])
    ->where('slug', '[a-z]+')->name('product');

// Machine-readable files
Route::get('/sitemap.xml', [SiteController::class, 'sitemap']);
Route::get('/robots.txt', [SiteController::class, 'robots']);
Route::get('/llms.txt', [SiteController::class, 'llms']);
Route::get('/llms-full.txt', [SiteController::class, 'llmsFull']);

// Old static-site URLs
Route::permanentRedirect('/download.html', '/download');
Route::permanentRedirect('/legal.html', '/legal');
Route::permanentRedirect('/index.html', '/');
