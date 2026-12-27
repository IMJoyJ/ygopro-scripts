--ダイナレスラー・コエロフィシラット
-- 效果：
-- 这个卡名的①的方法的特殊召唤在决斗中只能有1次。
-- ①：自己场上没有怪兽存在的场合，这张卡可以从手卡特殊召唤。把这个方法特殊召唤的这张卡作为连接召唤的素材的场合，不是「恐龙摔跤手」怪兽的连接召唤不能使用。
function c75366958.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤在决斗中只能有1次。①：自己场上没有怪兽存在的场合，这张卡可以从手卡特殊召唤。把这个方法特殊召唤的这张卡作为连接召唤的素材的场合，不是「恐龙摔跤手」怪兽的连接召唤不能使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,75366958+EFFECT_COUNT_CODE_OATH+EFFECT_COUNT_CODE_DUEL)
	e1:SetCondition(c75366958.spcon)
	e1:SetOperation(c75366958.spop)
	c:RegisterEffect(e1)
end
-- 特殊召唤手续条件函数：当己方怪兽区没有怪兽且至少有1个可用空位时，允许从手卡进行不入连锁的特殊召唤。
function c75366958.spcon(e,c)
	if c==nil then return true end
	-- 检查自身控制者的怪兽区怪兽数量是否为0。
	return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_MZONE,0)==0
		-- 检查自身控制者的主要怪兽区是否至少有1个可用空位。
		and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- 特殊召唤手续操作函数：为以此方法特召的自身附加连接素材限制效果；注意第27行 RESET_EVENT+0xff0000 误含 RESET_DISABLE（严重真缺陷，详见第7条）。
function c75366958.spop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 把这个方法特殊召唤的这张卡作为连接召唤的素材的场合，不是「恐龙摔跤手」怪兽的连接召唤不能使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e1:SetValue(c75366958.linklimit)
	-- [真实缺陷/YGO102] 第27行 e1:SetReset(RESET_EVENT+0xff0000) 严重自相矛盾：按 ocgcore/effect.h:151-164，0xff0000 包含 RESET_DISABLE（0x00010000）以及 TURN_SET/TOGRAVE/REMOVE/TEMP_REMOVE/TOHAND/TODECK/LEAVE（且漏了 RESET_TOFIELD）。而在 ocgcore/effect.cpp:629-638 与 card.cpp:1766-1768 中，对 owner==handler 的单卡效果检查/执行 RESET_DISABLE 时并不理会 EFFECT_FLAG_CANNOT_DISABLE。因此官方 FAQ 22419 明确要求「技能抽取」生效中特召也须保留的连接素材限制，会在技抽中特召时直接注册失败，或在被泡影/技抽/效遮无效时被错误清除。正确写法应去掉 RESET_DISABLE 改为 RESET_EVENT+RESETS_STANDARD。
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- 定义连接素材限制值函数：当拟连接召唤的目标怪兽不属于「恐龙摔跤手」（0x11a）字段时返回 true，禁止此卡作为其连接素材。
function c75366958.linklimit(e,c)
	if not c then return false end
	return not c:IsSetCard(0x11a)
end
