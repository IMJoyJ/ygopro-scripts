--八汰鏡
-- 效果：
-- 灵魂怪兽才能装备。装备怪兽在结束阶段时回到手卡效果可以不发动。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。
function c1200843.initial_effect(c)
	-- 灵魂怪兽才能装备。（发动时以场上1只表侧表示灵魂怪兽为对象并装备此卡）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c1200843.target)
	e1:SetOperation(c1200843.operation)
	c:RegisterEffect(e1)
	-- 装备怪兽在结束阶段时回到手卡效果可以不发动。（注：e2的SetRange属冗余无效设置，见第16行）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_SPIRIT_MAYNOT_RETURN)
	-- 【冗余无效调用 YGO332】ocgcore/effect.cpp对EFFECT_TYPE_EQUIP类型效果的生效判定根本不检查in_range（与EFFECT_TYPE_FIELD/EFFECT_TYPE_TARGET不同），因此此处e2:SetRange(LOCATION_SZONE)无任何实际作用，虽不影响功能但属无效冗余代码，应移除
	e2:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e2)
	-- 灵魂怪兽才能装备。（注册单卡装备限制EFFECT_EQUIP_LIMIT，限定合法装备对象为灵魂怪兽）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(c1200843.eqlimit)
	c:RegisterEffect(e3)
	-- 装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e4:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	e4:SetValue(c1200843.desval)
	c:RegisterEffect(e4)
end
c1200843.has_text_type=TYPE_SPIRIT
-- 装备限制判定函数：仅允许装备在灵魂怪兽（TYPE_SPIRIT）上
function c1200843.eqlimit(e,c)
	return c:IsType(TYPE_SPIRIT)
end
-- 装备对象过滤函数：表侧表示且为灵魂怪兽
function c1200843.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPIRIT)
end
-- 发动效果的target函数：校验并选取场上1只表侧表示灵魂怪兽作为装备对象
function c1200843.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c1200843.filter(chkc) end
	-- 发动条件检查：确认双方怪兽区是否存在至少1只表侧表示灵魂怪兽
	if chk==0 then return Duel.IsExistingTarget(c1200843.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送「请选择要装备的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家在双方怪兽区选择1只表侧表示灵魂怪兽作为效果对象
	Duel.SelectTarget(tp,c1200843.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 发动效果的operation函数：若此卡与对象怪兽仍与本效果有联系且对象仍为表侧表示，则将此卡装备给该怪兽
function c1200843.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁选取的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 把这张卡作为装备卡装备给对象怪兽tc
		Duel.Equip(tp,c,tc)
	end
end
-- 代替破坏理由判定函数：仅当装备怪兽因战斗被破坏（REASON_BATTLE）时触发代替破坏
function c1200843.desval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
