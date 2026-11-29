const User = require('../models/User');

exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;
    let user = await User.findOne({ email });
    if (!user) {
      // Create user if not exists for quick prototyping
      user = await User.create({
        name: email.split('@')[0],
        email,
        password: password || '123456',
        role: email.includes('pilot') ? 'pilot' : 'owner_admin',
      });
    }
    res.json({
      success: true,
      user,
      token: 'jwt_mock_token_agridrone_' + user._id,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

exports.getUsers = async (req, res) => {
  try {
    const users = await User.find().select('-password');
    res.json(users);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
