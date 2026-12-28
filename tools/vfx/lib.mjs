import './repo/src/loaders.js'
import {defaultState,stateOf} from './repo/src/api/state.js'
import {byId} from './repo/src/catalog/collection.js'
import {createRenderer} from './repo/mcp/render/browser.mjs'
export {defaultState,stateOf,byId}
export const span=s=>s.duration/((s.rate||1)*(s.energy||1))
export const rd=()=>createRenderer({root:new URL('./repo',import.meta.url).pathname,profiles:new URL('./prof',import.meta.url).pathname,log:m=>console.error(m)})
