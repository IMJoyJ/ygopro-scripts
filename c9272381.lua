--星輝士 セイクリッド・ダイヤ
-- 效果：
-- 光属性5星怪兽×3只以上
-- 这张卡也能在自己主要阶段2在「星辉士 星圣冬钻龙」以外的自己场上的「星骑士」超量怪兽上面重叠来超量召唤。
-- ①：只要持有超量素材的这张卡在怪兽区域存在，双方不能从卡组把卡送去墓地，从墓地回到手卡的卡不回到手卡而除外。
-- ②：对方把暗属性怪兽的效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效并破坏。
function c9272381.initial_effect(c)
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_LIGHT),5,3,c9272381.ovfilter,aux.Stringid(9272381,0),99)  --"是否在「星骑士」超量怪兽上面重叠超量召唤？"
	c:EnableReviveLimit()
	-- ①：只要持有超量素材的这张卡在怪兽区域存在，双方不能从卡组把卡送去墓地（禁止将卡组的卡送入墓地）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_TO_GRAVE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_DECK,LOCATION_DECK)
	e1:SetCondition(c9272381.effcon)
	c:RegisterEffect(e1)
	-- ①：只要持有超量素材的这张卡在怪兽区域存在，双方不能从卡组把卡送去墓地（禁止双方玩家执行从卡组堆墓/丢弃操作）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_DISCARD_DECK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,1)
	e2:SetCondition(c9272381.effcon)
	c:RegisterEffect(e2)
	-- ①：只要持有超量素材的这张卡在怪兽区域存在，从墓地回到手卡的卡不回到手卡而除外（【缺陷】e3 缺少 EFFECT_FLAG_IGNORE_IMMUNE，见 id 4）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	-- 【脚本缺陷/YGO343】真实缺陷：e3 为全场墓地回手去向重定向效果（EFFECT_TO_HAND_REDIRECT），未设置 EFFECT_FLAG_IGNORE_IMMUNE；ocgcore 的 card::destination_redirect 经 filter_effect/default_aura_filter 会检查效果免疫，导致墓地中若存在不受怪兽效果影响的卡尝试回手时将绕过重定向而正常回到手卡。按 OCG 裁定此类全场去向改写效果不受怪兽效果抗性影响，正确写法应补充 e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。
	e3:SetCode(EFFECT_TO_HAND_REDIRECT)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_GRAVE,LOCATION_GRAVE)
	e3:SetValue(LOCATION_REMOVED)
	e3:SetCondition(c9272381.effcon)
	c:RegisterEffect(e3)
	-- ②：对方把暗属性怪兽的效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效并破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(9272381,1))  --"无效并破坏"
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCondition(c9272381.condition)
	e4:SetCost(c9272381.cost)
	e4:SetTarget(c9272381.target)
	e4:SetOperation(c9272381.operation)
	c:RegisterEffect(e4)
end
-- 定义重叠超量召唤的过滤函数：判定怪兽是否为当前主要阶段2可叠放的「星骑士」超量怪兽
function c9272381.ovfilter(c)
	-- 检查卡表侧表示、属于「星骑士」字段（0x9c）、为超量怪兽、不是「星辉士 星圣冬钻龙」自身，且当前为主要阶段2
	return c:IsFaceup() and c:IsSetCard(0x9c) and c:IsType(TYPE_XYZ) and not c:IsCode(9272381) and Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- 定义①效果的生效条件：判断本卡是否持有超量素材
function c9272381.effcon(e)
	return e:GetHandler():GetOverlayCount()>0
end
-- 定义②效果的发动条件：检查是否为对方发动的暗属性怪兽效果且该连锁发动可被无效
function c9272381.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁 ev 发动时的属性信息（CHAININFO_TRIGGERING_ATTRIBUTE）
	local attr=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_ATTRIBUTE)
	-- 检查发动玩家为对方、发动类型为怪兽效果、发动时属性包含暗属性，且该连锁的发动可被无效
	return ep~=tp and re:IsActiveType(TYPE_MONSTER) and attr&ATTRIBUTE_DARK>0 and Duel.IsChainNegatable(ev)
end
-- 定义②效果的代价：检查并从本卡取除1个超量素材
function c9272381.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义②效果的对象与操作信息：必定设置无效发动信息，若发动卡可破坏且与原连锁相关则追加破坏信息
function c9272381.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记使连锁 eg 的发动无效（CATEGORY_NEGATE）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 登记破坏连锁发动卡 eg（CATEGORY_DESTROY）的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 定义②效果的处理：使对方暗属性怪兽效果的发动无效，若成功且该卡仍与原连锁关联则将其破坏
function c9272381.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使连锁 ev 的发动无效，并检查该效果的发动卡是否仍与连锁 re 相关联
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因（REASON_EFFECT）破坏连锁发动卡 eg
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
