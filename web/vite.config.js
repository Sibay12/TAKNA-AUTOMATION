import { defineConfig } from 'vite';
export default defineConfig({
 server:{host:'127.0.0.1',port:5173,strictPort:true,proxy:{
  '/auth':{target:'http://127.0.0.1:8000'},
  '/health':{target:'http://127.0.0.1:8000'},
  '/agents':{target:'http://127.0.0.1:8000'},
  '/tasks':{target:'http://127.0.0.1:8000'},
  '/integrations':{target:'http://127.0.0.1:8000'},
  '/publishing':{target:'http://127.0.0.1:8000'},
  '/whatsapp':{target:'http://127.0.0.1:8000'}
 }},
 preview:{host:'127.0.0.1',port:4173,strictPort:true}
});
