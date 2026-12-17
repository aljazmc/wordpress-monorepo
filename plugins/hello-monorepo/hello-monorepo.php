<?php
/**
 * Plugin Name: Hello Monorepo
 * Description: Adds the [hello] shortcode, which says hello: the template for new plugins of wordpress-monorepo.
 * Version: 0.1.0
 * Requires at least: 6.8
 * Requires PHP: 8.2
 * Author: aljazmc
 * License: MIT
 * License URI: https://opensource.org/license/mit
 * Text Domain: hello-monorepo
 * Update URI: false
 *
 * @package Hello_Monorepo
 */

defined( 'ABSPATH' ) || exit;

/**
 * Renders the [hello] shortcode.
 *
 * @return string The greeting.
 */
function hello_monorepo_shortcode() {
	return '<p class="hello">' . esc_html__( 'Hello from wordpress-monorepo!', 'hello-monorepo' ) . '</p>';
}
add_shortcode( 'hello', 'hello_monorepo_shortcode' );
