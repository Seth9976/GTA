// main.js
var React = require('react');
var ReactDOM = require('react-dom');
var LogReader = require('./LogReader.js');


ReactDOM.render(
  <LogReader messages={[]} />,
  document.getElementById('content')
);



