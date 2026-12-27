--レッドアイズ・ブラックフルメタルドラゴン
-- 效果：
-- 这张卡不能通常召唤，用把5星以上的龙族怪兽解放发动的「金属化·强化反射装甲」的效果可以特殊召唤。这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。从卡组把1张「金属化」陷阱卡在自己场上盖放，这张卡回到卡组。
-- ②：对方把效果发动时才能发动。那个发动无效。那之后，可以给与对方为对方场上1只攻击表示怪兽的原本攻击力数值的伤害。
local s,id,o=GetID()
-- 初始化卡片效果：注册「金属化·强化反射装甲」关联卡名、苏生限制，以及①手卡展示盖放「金属化」陷阱并回卡组、②无效对方效果发动并可选给予伤害的两个效果。（注：静态分析YGO253报缺少5星等级判定属误报，相关条件已在s.mfilter中以lv>=5实现并挂至s.Metallization_material供89812483调用）
function s.initial_effect(c)
	-- 注册卡文记载的关联卡名：89812483（「金属化·强化反射装甲」）
	aux.AddCodeList(c,89812483)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：把手卡的这张卡给对方观看才能发动。从卡组把1张「金属化」陷阱卡在自己场上盖放，这张卡回到卡组。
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
	-- ②：对方把效果发动时才能发动。那个发动无效。那之后，可以给与对方为对方场上1只攻击表示怪兽的原本攻击力数值的伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"发动无效"
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.negcon)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
end
-- 定义「金属化·强化反射装甲」的解放素材条件回调（供s.Metallization_material引用）：要求解放数量为1、等级5星以上且种族包含龙族
function s.mfilter(ft,lv,race,att)
	return ft==1 and lv>=5 and bit.band(race,RACE_DRAGON)==RACE_DRAGON
end
s.Metallization_material=s.mfilter
-- 定义①效果的发动代价函数：检查手卡的这张卡目前是否未处于公开状态（用于满足给对方观看的条件）
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 筛选器：判断卡片c是否为可盖放的「金属化」(0x1ba)陷阱卡
function s.setfilter(c)
	return c:IsSetCard(0x1ba) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- 定义①效果的发动检查部分：确认自己魔法·陷阱区有空位、卡组存在可盖放的「金属化」陷阱卡且这张卡可以返回卡组
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己魔法·陷阱区域是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己卡组是否存在至少1张满足条件的「金属化」陷阱卡
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
		and c:IsAbleToDeck() end
end
-- 定义①效果的处理函数：确认魔陷区空位后从卡组选1张「金属化」陷阱卡盖放，成功后将仍与效果有关联的本卡洗回卡组
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若处理时自己魔法·陷阱区域已无空位，则直接中止
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从自己卡组选择1张可盖放的「金属化」陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	-- 若成功将选出的陷阱卡盖放至自己场上，且本卡仍与当前效果有关联
	if tc and Duel.SSet(tp,tc)~=0 and c:IsRelateToEffect(e) then
		-- 以效果原因将这张卡返回持有者卡组并洗牌
		Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- 定义②效果的发动条件函数：本卡未被战斗破坏确定，且发动效果的是对方、该连锁可被无效
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认本卡不是战斗破坏待离场状态、触发玩家rp为对方（1-tp）且当前连锁ev的发动可被无效
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and rp==1-tp and Duel.IsChainNegatable(ev)
end
-- 筛选器：判断卡片c是否为原本攻击力大于0的表侧攻击表示怪兽
function s.damfilter(c)
	return c:GetBaseAttack()>0 and c:IsPosition(POS_FACEUP_ATTACK)
end
-- 定义②效果的对象设定函数：登记无效该效果发动的操作信息
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：预计使触发连锁的卡片eg（1张）的发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 定义②效果的处理函数：无效对方效果的发动后，若对方场上有原本攻击力大于0的攻击表示怪兽，则可选择其中1只并给与对方等值伤害
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 若成功使对方效果发动无效，且对方怪兽区存在满足damfilter的怪兽，并询问玩家是否追加给予伤害
	if Duel.NegateActivation(ev) and Duel.IsExistingMatchingCard(s.damfilter,tp,0,LOCATION_MZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否再给予伤害"
		-- 插入效果中断点，使无效发动与追加伤害视为不同时处理
		Duel.BreakEffect()
		-- 向自己发送选择提示：请选择表侧表示的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 让玩家从对方怪兽区域选择1只原本攻击力大于0的表侧攻击表示怪兽（不取对象）
		local g=Duel.SelectMatchingCard(tp,s.damfilter,tp,0,LOCATION_MZONE,1,1,nil)
		local tc=g:GetFirst()
		-- 播放所选怪兽的指示动画（向对方明示选择的怪兽）
		Duel.HintSelection(g)
		-- 以效果原因给与对方数值等于该怪兽原本攻击力的伤害
		Duel.Damage(1-tp,tc:GetBaseAttack(),REASON_EFFECT)
	end
end
