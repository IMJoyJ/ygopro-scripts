--急転直下
-- 效果：
-- 对方把以墓地存在的卡为对象的魔法·陷阱·效果怪兽的效果发动的场合这张卡破坏。这张卡的效果让这张卡被破坏送去墓地时，对方把墓地存在的卡全部加入卡组洗切。
function c79718768.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 对方把以墓地存在的卡为对象的魔法·陷阱·效果怪兽的效果发动的场合这张卡破坏。（本效果负责在成为对象时记录对方发动且取墓地卡为对象的效果re）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EVENT_BECOME_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetOperation(c79718768.desop1)
	c:RegisterEffect(e2)
	-- 对方把以墓地存在的卡为对象的魔法·陷阱·效果怪兽的效果发动的场合这张卡破坏。（本效果负责在对应连锁处理结束后立即不入连锁破坏自身）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_CHAIN_SOLVED)
	e3:SetRange(LOCATION_SZONE)
	e3:SetOperation(c79718768.desop2)
	c:RegisterEffect(e3)
	e3:SetLabelObject(e2)
	-- 这张卡的效果让这张卡被破坏送去墓地时，对方把墓地存在的卡全部加入卡组洗切。【脚本缺陷】e4:SetCategory 错写为 CATEGORY_TOHAND，漏写 CATEGORY_TODECK；且缺少 SetTarget 登记 CATEGORY_TODECK 的 OperationInfo，导致王家长眠之谷等效果无法正确联动判定。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(79718768,0))  --"返回卡组"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_SINGLE)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCondition(c79718768.retcon)
	e4:SetOperation(c79718768.retop)
	c:RegisterEffect(e4)
end
-- 监听成为对象的事件：若发动者为对方、效果带有取对象标志且对象中至少有1张卡位于墓地，则把该效果re存入LabelObject供连锁结束时核对，否则清空记录。
function c79718768.desop1(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
		or not eg:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then
		e:SetLabelObject(nil)
	else e:SetLabelObject(re) end
end
-- 监听连锁处理结束事件：取出e2记录的效果pe，若pe非空且正是刚处理完毕的效果re，则不入连锁破坏自身。
function c79718768.desop2(e,tp,eg,ep,ev,re,r,rp)
	local pe=e:GetLabelObject():GetLabelObject()
	if pe and pe==re then
		-- 以效果破坏原因将这张卡自身破坏送去墓地（不入连锁）。
		Duel.Destroy(e:GetHandler(),REASON_EFFECT)
	end
end
-- 发动条件：检查这张卡送去墓地是否由这张卡自身的效果引起。
function c79718768.retcon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:GetHandler()==e:GetHandler()
end
-- 获取对方墓地的全部卡片并洗回持有者卡组。【脚本缺陷】未配置 SetTarget 的 OperationInfo，且结算漏用 aux.NecroValleyNegateCheck/aux.NecroValleyFilter，王家长眠之谷在场时无法正确无效该离墓处理。
function c79718768.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方墓地中的全部卡片。【脚本缺陷 YGO384】该效果缺少可触发王家长眠之谷 disop 自动无效的 SetTarget/SetOperationInfo(..., ct>0, 1-tp, LOCATION_GRAVE)，且此处未用 aux.NecroValleyFilter / NecroValleyNegateCheck 防护，会导致王家长眠之谷在场时仍把对方墓地卡片洗回卡组。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_GRAVE)
	-- 将对方墓地的全部卡片以效果原因加入持有者卡组并洗切。【脚本缺陷 YGO402】发动型效果 e4 的 SetCategory 错写为 CATEGORY_TOHAND，未包含 CATEGORY_TODECK，会导致依赖效果分类判定的卡片误判；正确写法应改为 e4:SetCategory(CATEGORY_TODECK)。
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
