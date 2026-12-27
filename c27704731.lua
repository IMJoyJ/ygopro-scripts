--鋼炎の剣士
-- 效果：
-- 这张卡不能通常召唤，用把5星以上的战士族怪兽解放发动的「金属化·强化反射装甲」的效果可以特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。把「钢炎之剑士」以外的有「金属化·强化反射装甲」的卡名记述的1张卡从卡组加入手卡，这张卡回到卡组。
-- ②：只要这张卡在怪兽区域存在，每次对方把效果发动，这张卡的攻击力上升300，给与对方500伤害。
local s,id,o=GetID()
-- 初始化卡片效果：登记卡名记述「金属化·强化反射装甲」（89812483）、启用苏生限制，并注册手卡起动效果e1（展示检索后自身回卡组）以及实现永续效果②的连锁记录辅助e2与连锁结算后增攻烧血e3。（注：YGO253为误报，5星战士族条件已在第35-38行s.Metallization_material回调实现。）
function s.initial_effect(c)
	-- 登记本卡文本记述了「金属化·强化反射装甲」（89812483），供aux.IsCodeListed检索关联卡使用。
	aux.AddCodeList(c,89812483)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：把手卡的这张卡给对方观看才能发动。把「钢炎之剑士」以外的有「金属化·强化反射装甲」的卡名记述的1张卡从卡组加入手卡，这张卡回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 辅助记录（用于实现②永续效果）：在对方发动效果（EVENT_CHAINING）时，于这张卡上打上持续到该连锁结束的Flag标记（设EFFECT_FLAG_CANNOT_DISABLE确保被无效前的连锁记录正常维护）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(s.regop)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在怪兽区域存在，每次对方把效果发动，这张卡的攻击力上升300，给与对方500伤害。（以EVENT_CHAIN_SOLVED不入连锁永续处理实现；注意s.damop内e1漏写RESET_DISABLE，详见第76行。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVED)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.damcon)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
end
-- 这张卡不能通常召唤，用把5星以上的战士族怪兽解放发动的「金属化·强化反射装甲」的效果可以特殊召唤。（本函数挂至s.Metallization_material，由金属化·强化反射装甲89812483回调检查解放怪兽是否表侧/1只、等级5星以上且为战士族。）
function s.mfilter(ft,lv,race,att)
	return ft==1 and lv>=5 and race&RACE_WARRIOR~=0
end
s.Metallization_material=s.mfilter
-- ①效果的发动代价检查函数：确认手卡的这张卡当前未处于公开状态（与官方FAQ fid=20844「真实之眼等持续公开手卡时不能发动」裁定一致）。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- ①效果的检索过滤函数：筛选「钢炎之剑士」以外、文本记述了「金属化·强化反射装甲」（89812483）且可加入手卡的卡。
function s.thfilter(c)
	-- 排除本卡自身卡名（id），判定卡文记述了89812483且能够加入手卡。
	return not c:IsCode(id) and aux.IsCodeListed(c,89812483) and c:IsAbleToHand()
end
-- ①效果的目标函数：校验卡组存在符合条件的检索卡且手卡的这张卡可回卡组，并登记检索1张加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动前确认自己卡组存在可检索的目标卡，且手卡中的这张卡自身能够返回卡组。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) and c:IsAbleToDeck() end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选1张符合条件的卡加入手卡并向对方确认，若成功且本卡仍与效果有联系，则将这张卡洗回卡组。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向玩家tp发送HINTMSG_ATOHAND提示，指示选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从自己卡组选择1张满足thfilter的卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入玩家tp的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡给对方（1-tp）观看确认。
		Duel.ConfirmCards(1-tp,g)
		if c:IsRelateToEffect(e) then
			-- 将手卡的这张卡以效果原因洗回卡组（SEQ_DECKSHUFFLE）。
			Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
-- e2辅助效果处理函数：每当有效果发动时，给这张卡注册一个带RESET_CHAIN的临时Flag（去除RESET_TURN_SET防止翻面时序问题，连锁结算完毕即清理）。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_CHAIN,0,1)
end
-- e3处理条件函数：校验当前结算完成的连锁发动玩家ep为对方（ep~=tp），且这张卡带有该连锁记录的Flag（证明对方发动效果时本卡已在场且该效果未被发动无效）。
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return ep~=tp and c:GetFlagEffect(id)~=0
end
-- e3处理函数（实现②）：弹出HINT_CARD提示，给这张卡自身永久增加300攻击力并给对方500点效果伤害（注意第76行e1缺少RESET_DISABLE的真实缺陷）。
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方提示本卡永续效果②正在适用（不入连锁的卡片动画提示）。
	Duel.Hint(HINT_CARD,0,id)
	local c=e:GetHandler()
	-- 每次对方把效果发动，这张卡的攻击力上升300。（注意：此处SetReset缺少RESET_DISABLE，详见第76行。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(300)
	-- 【真实缺陷 / YGO401】给自身施加的EFFECT_UPDATE_ATTACK效果（owner==handler==c）未在SetReset中包含RESET_DISABLE！按ocgcore/effect.cpp:88,629-637及官方OCG FAQ 18191（自身攻守变更效果在自身被无效后不再恢复），当被无限泡影/效果遮蒙者等临时无效时，e1仅被临时压制而未重置移除，回合结束无效解除后此前累计的+300攻会错误回弹；应改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
	-- 给与对方玩家（1-tp）500点效果伤害（REASON_EFFECT）。
	Duel.Damage(1-tp,500,REASON_EFFECT)
end
