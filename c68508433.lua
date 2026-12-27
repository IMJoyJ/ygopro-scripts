--大精霊機巧軍－ペンデュラム・ルーラー
-- 效果：
-- ←1 【灵摆】 1→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。这张卡回到额外卡组。那之后，可以从自己的卡组·额外卡组（表侧）把1只7星灵摆怪兽加入手卡。
-- 【怪兽效果】
-- 7星以上的灵摆怪兽＋灵摆怪兽
-- 这个卡名的③的怪兽效果1回合可以使用最多2次。
-- ①：场上的这张卡不会被效果破坏。
-- ②：只要这张卡在怪兽区域存在，除不持有等级的灵摆怪兽外对方怪兽不能攻击。
-- ③：把自己场上1只怪兽解放，以对方场上1张卡为对象才能发动。那张卡破坏，给与对方1600伤害。
-- ④：1回合1次，自己主要阶段才能发动。这张卡在自己的灵摆区域放置。
local s,id,o=GetID()
-- 初始化「大精灵机巧军-灵摆支配者」：设置苏生限制、融合召唤手续、灵摆属性，并注册灵摆效果①及怪兽效果①②③④
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：7星以上的灵摆怪兽＋灵摆怪兽（允许使用融合代替素材，可使用素材进行融合召唤）
	aux.AddFusionProcMix(c,true,true,s.matfilter1,s.matfilter2)
	-- 启用灵摆怪兽属性（参数 false 表示不额外自动注册灵摆发动效果，由其他流程或手动控制）
	aux.EnablePendulumAttribute(c,false)
	-- 灵摆效果①：自己主要阶段才能发动。这张卡回到额外卡组。那之后，可以从自己的卡组·额外卡组（表侧）把1只7星灵摆怪兽加入手卡。（【真实脚本缺陷 / YGO402】e1 的 SetCategory 仅写了 CATEGORY_TOHAND+CATEGORY_SEARCH，漏写了 CATEGORY_TODECK。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回到额外卡组"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.ptg)
	e1:SetOperation(s.pop)
	c:RegisterEffect(e1)
	-- 怪兽效果①：场上的这张卡不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 怪兽效果②：只要这张卡在怪兽区域存在，除不持有等级的灵摆怪兽外对方怪兽不能攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetTarget(s.atktg)
	c:RegisterEffect(e3)
	-- 怪兽效果③：把自己场上1只怪兽解放，以对方场上1张卡为对象才能发动。那张卡破坏，给与对方1600伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"破坏"
	e4:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(2,id+o)
	e4:SetCost(s.descost)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
	-- 怪兽效果④：1回合1次，自己主要阶段才能发动。这张卡在自己的灵摆区域放置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,2))  --"在灵摆区域放置"
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetTarget(s.pztg)
	e5:SetOperation(s.pzop)
	c:RegisterEffect(e5)
end
-- 融合素材1过滤函数：要求是7星以上的灵摆怪兽（内部第62行 IsType 存在 YGO318 警告）
function s.matfilter1(c)
	-- 【真实脚本缺陷 / YGO318】融合召唤手续素材过滤使用了通用谓词 c:IsType(TYPE_PENDULUM)，应改用融合素材专用接口 c:IsFusionType(TYPE_PENDULUM)，以正确兼容追加或变更融合素材类型/属性/字段/卡名的效果。
	return c:IsType(TYPE_PENDULUM) and c:IsLevelAbove(7)
end
-- 融合素材2过滤函数：要求是灵摆怪兽（内部第65行 IsType 存在 YGO318 警告）
function s.matfilter2(c)
	-- 【真实脚本缺陷 / YGO318】融合召唤手续素材过滤使用了通用谓词 c:IsType(TYPE_PENDULUM)，应改用融合素材专用接口 c:IsFusionType(TYPE_PENDULUM)，以正确兼容追加或变更融合素材类型/属性/字段/卡名的效果。
	return c:IsType(TYPE_PENDULUM)
end
-- 检索过滤函数：筛选卡组或额外卡组表侧表示（IsFaceupEx）且可加入手卡的7星灵摆怪兽
function s.thfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsLevel(7) and c:IsAbleToHand()
		and c:IsFaceupEx()
end
-- 灵摆效果①的发动校验函数：检查这张卡是否可以回到额外卡组，并声明从卡组·额外卡组加入手卡的操作信息（缺少 CATEGORY_TODECK 的 SetOperationInfo 声明）
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtra() end
	-- 声明本次连锁的操作信息：预计从自己卡组或额外卡组将1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- 灵摆效果①的处理函数：将这张卡送回额外卡组，成功进入额外卡组后可自选把卡组·额外卡组（表侧）1只7星灵摆怪兽加入手卡
function s.pop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实脚本缺陷 / YGO402】检查这张卡仍与当前连锁有联系，并将其送回额外卡组（Duel.SendtoDeck 对灵摆卡会移入额外卡组）；但 e1 的 SetCategory 仅声明了 CATEGORY_TOHAND+CATEGORY_SEARCH，漏写了 CATEGORY_TODECK（且 ptg 也未声明回卡组/额外卡组的 SetOperationInfo）。影响：依赖 IsHasCategory(CATEGORY_TODECK) 的判定/AI 会漏认此效果包含回到额外卡组操作。正确做法：补充 CATEGORY_TODECK 到 SetCategory。
	if c:IsRelateToChain() and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
		and c:IsLocation(LOCATION_EXTRA)
		-- 检查卡组或额外卡组（表侧）是否存在可加入手卡的7星灵摆怪兽
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil)
		-- 询问控制者是否要把1只7星灵摆怪兽加入手卡
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否把怪兽加入手卡？"
		-- 向控制者发送提示信息：请选择要加入手牌的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让控制者从卡组·额外卡组（表侧）选择1只7星灵摆怪兽
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil)
		if #g>0 then
			-- 中断当前效果处理（使后续加入手卡与前一步回到额外卡组视为不同时处理，可能造成错时点）
			Duel.BreakEffect()
			-- 将所选的7星灵摆怪兽以效果原因加入手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方确认所加入手卡的卡
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- 攻击限制目标函数：除了不持有等级（等级为0）的灵摆怪兽外，返回 true 表示禁止攻击
function s.atktg(e,c)
	return not (c:IsType(TYPE_PENDULUM) and c:GetLevel()==0)
end
-- 破坏候选过滤函数：排除作为解放代价的怪兽本身及其装备卡（避免解放后装备卡自毁导致对象消失）
function s.desfilter(c,rc)
	return c:GetEquipTarget()~=rc and c~=rc
end
-- 解放代价过滤函数：检查解放卡 c 后对方场上是否仍至少有1张可作为破坏对象的卡
function s.costfilter(c,tp)
	-- 确认对方场上存在除 c 及装备于 c 的卡以外至少1张可成为对象的卡
	return Duel.IsExistingTarget(s.desfilter,tp,0,LOCATION_ONFIELD,1,c,c)
end
-- 怪兽效果③的发动代价函数：检查并解放自己场上1只满足 costfilter 的怪兽
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自己场上是否存在满足 costfilter 的可解放怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.costfilter,1,nil,tp) end
	-- 让控制者选择要作为代价解放的1只怪兽
	local g=Duel.SelectReleaseGroup(tp,s.costfilter,1,1,nil,tp)
	-- 以代价（REASON_COST）解放所选的怪兽
	Duel.Release(g,REASON_COST)
end
-- 怪兽效果③的发动校验与取对象函数：选择对方场上1张卡为对象，设定伤害目标玩家与数值并声明破坏和伤害操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 发动条件检查：确认对方场上是否存在至少1张可成为对象的卡
	if chk==0 then return Duel.IsExistingTarget(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向控制者发送提示信息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者选择对方场上1张卡作为破坏对象
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的对象玩家为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 设置当前连锁的对象参数（伤害数值）为1600
	Duel.SetTargetParam(1600)
	-- 声明本次连锁的操作信息：破坏所选的1张对象卡（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 声明本次连锁的操作信息：给与对方1600点效果伤害（CATEGORY_DAMAGE）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1600)
end
-- 怪兽效果③的处理函数：破坏对象卡，成功破坏后给与对方1600点效果伤害
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象卡
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与当前连锁有联系且在场上，并以效果原因将其破坏且破坏成功
	if tc:IsRelateToChain() and tc:IsOnField() and Duel.Destroy(tc,REASON_EFFECT)>0 then
		-- 获取当前连锁保存的对象玩家（对方）与对象参数（伤害值1600）
		local p,dam=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
		if dam>0 then
			-- 以效果原因对对方造成1600点伤害
			Duel.Damage(p,dam,REASON_EFFECT)
		end
	end
end
-- 怪兽效果④的发动校验函数：检查自己灵摆区域是否有空位且这张卡当前为灵摆怪兽
function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己左侧或右侧灵摆区域是否至少有1个空位
	if chk==0 then return (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		and e:GetHandler():IsType(TYPE_PENDULUM) end
end
-- 怪兽效果④的处理函数：若这张卡仍与当前连锁有联系，将其表侧表示放置在自己灵摆区域
function s.pzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡表侧表示移动到自己的灵摆区域并启用其灵摆效果
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
