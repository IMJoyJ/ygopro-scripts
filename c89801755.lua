--深淵の指名者
-- 效果：
-- 支付1000基本分。种族和属性各宣言一样。对方从手卡·卡组选取宣言的种族和属性2样1致的1张怪兽卡送去墓地。
function c89801755.initial_effect(c)
	-- 支付1000基本分。种族和属性各宣言一样。对方从手卡·卡组选取宣言的种族和属性2样1致的1张怪兽卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCost(c89801755.cost)
	e1:SetTarget(c89801755.target)
	e1:SetOperation(c89801755.activate)
	c:RegisterEffect(e1)
end
-- 发动代价函数：检查并支付1000点基本分。
function c89801755.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方玩家是否能够支付1000点基本分。
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让己方玩家支付1000点基本分作为发动代价。
	Duel.PayLPCost(tp,1000)
end
-- 发动目标函数：宣言1种属性和1种种族，记录属性到Label，设置对象玩家为对方、对象参数为种族，并声明送墓操作信息。注意：e1注册时漏写了e1:SetCategory(CATEGORY_TOGRAVE)。
function c89801755.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向己方玩家发送提示信息：“请选择要宣言的属性”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)  --"请选择要宣言的属性"
	-- 让己方玩家从全部属性中宣言1种属性。
	local att=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL)
	-- 向己方玩家发送提示信息：“请选择要宣言的种族”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RACE)  --"请选择要宣言的种族"
	-- 让己方玩家从全部种族中宣言1种种族。
	local rc=Duel.AnnounceRace(tp,1,RACE_ALL)
	e:SetLabel(att)
	-- 将当前连锁的对象玩家设置为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 将宣言的种族值写入当前连锁的对象参数。
	Duel.SetTargetParam(rc)
	-- 设置从对方手卡·卡组将1张卡送去墓地的操作信息（CATEGORY_TOGRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_HAND+LOCATION_DECK)
end
-- 送墓怪兽过滤函数：检查卡片是否同时符合宣言的种族与属性且可以被送去墓地。
function c89801755.filter(c,rc,att)
	return c:IsRace(rc) and c:IsAttribute(att) and c:IsAbleToGrave()
end
-- 效果处理函数：读取宣言的属性、对象玩家与种族，让对方从自己的手卡·卡组选择1只满足条件的怪兽并送去墓地。注意：Duel.SendtoGrave对应e1缺少SetCategory(CATEGORY_TOGRAVE)（YGO402）。
function c89801755.activate(e,tp,eg,ep,ev,re,r,rp)
	local att=e:GetLabel()
	-- 从当前连锁信息中获取对象玩家p（对方）和对象参数rc（宣言的种族）。
	local p,rc=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 发送选择提示信息：“请选择要送去墓地的卡”（注意：脚本此处误传tp而非对象玩家p，导致提示发给了发动方而非需要选卡的对方）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让对象玩家p从自己的手卡·卡组中选择1只同时符合宣言种族与属性且可送墓的怪兽。
	local g=Duel.SelectMatchingCard(p,c89801755.filter,p,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,rc,att)
	if g:GetCount()>0 then
		-- 【脚本缺陷/YGO402】将对方选出的怪兽以效果原因送去墓地；但发动型效果e1在注册时完全遗漏了e1:SetCategory(CATEGORY_TOGRAVE)（尽管target中已设置CATEGORY_TOGRAVE的操作信息）。影响：依赖Effect.IsHasCategory(CATEGORY_TOGRAVE)的分类判定或AI检索无法识别本卡为送墓效果。正确写法：在e1初始化中补上e1:SetCategory(CATEGORY_TOGRAVE)。
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
