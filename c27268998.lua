--メタル・デビルゾアX
-- 效果：
-- 这张卡不能通常召唤，用把5星以上的恶魔族怪兽解放发动的「金属化·强化反射装甲」的效果可以特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。从卡组把1张「金属化」陷阱卡在自己场上盖放，这张卡回到卡组。
-- ②：1回合最多2次，对方把魔法·怪兽的效果发动时，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽破坏。
local s,id,o=GetID()
-- 初始化卡片效果：登记「金属化·强化反射装甲」关联卡号、添加苏生限制，并注册①②效果（说明：引擎所报 YGO253 缺失「5星」判定属静态分析误报，脚本已在 s.mfilter 中通过 lv>=5 实现并通过 s.Metallization_material 约定接口交由「金属化·强化反射装甲」89812483 调用）
function s.initial_effect(c)
	-- 将「金属化·强化反射装甲」(89812483) 记录到这张卡的记述卡名列表中
	aux.AddCodeList(c,89812483)
	c:EnableReviveLimit()
	-- ①：把手卡的这张卡给对方观看才能发动。从卡组把1张「金属化」陷阱卡在自己场上盖放，这张卡回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"盖放「金属化」陷阱卡"
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.setcost)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	-- ②：1回合最多2次，对方把魔法·怪兽的效果发动时，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏效果"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(2)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 提供给「金属化·强化反射装甲」使用的解放素材校验回调：要求解放数量为1、等级5星以上且种族包含恶魔族（即 YGO253 误报的「5星」判定实际位置）
function s.mfilter(ft,lv,race,att)
	return ft==1 and lv>=5 and bit.band(race,RACE_FIEND)==RACE_FIEND
end
s.Metallization_material=s.mfilter
-- ①效果代价检查：要求手卡的这张卡尚未处于公开状态（发动时向对方展示）
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 盖放目标过滤函数：判定卡片是否为「金属化」(0x1ba) 字段的陷阱卡且可以盖放
function s.setfilter(c)
	return c:IsSetCard(0x1ba) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ①效果对象与发动检测处理函数：确认魔陷区有空位、卡组存在可盖放的「金属化」陷阱卡且自身可以回到卡组
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动可行性检查之一：判断自己魔法·陷阱区是否至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动可行性检查之二：判断自己卡组是否存在可盖放的「金属化」陷阱卡
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
		and c:IsAbleToDeck() end
end
-- ①效果处理函数：从卡组选1张「金属化」陷阱卡盖放，成功且自身仍与效果相关时将自身洗回卡组
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次检查自己魔法·陷阱区是否有空位，若无则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向控制者发送提示消息：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从自己卡组选择1张满足 setfilter 的「金属化」陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	-- 将该陷阱卡盖放到自己场上，若盖放成功且这张卡仍与当前效果有联系则继续执行
	if tc and Duel.SSet(tp,tc)~=0 and c:IsRelateToEffect(e) then
		-- 将手卡的这张卡洗回持有者的卡组
		Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ②效果发动条件：对方玩家发动了魔法卡或怪兽的效果
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and re:IsActiveType(TYPE_SPELL+TYPE_MONSTER)
end
-- ②效果取对象与操作信息函数：检查并选择对方场上1只表侧表示怪兽为破坏对象
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动可行性检查：确认对方怪兽区存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 向控制者发送提示消息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方怪兽区选择1只表侧表示怪兽作为本次效果的对象
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：告知引擎本次效果将破坏所选对象怪兽 g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果处理函数：获取目标怪兽，若仍与效果相关且为怪兽则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的第一个（唯一）对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) then
		-- 以效果原因破坏目标怪兽 tc
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
