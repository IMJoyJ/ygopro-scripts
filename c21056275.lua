--武装蜂起
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从手卡·卡组把1只攻击力1000以下的昆虫族怪兽特殊召唤。这个效果从卡组特殊召唤的场合，再把自己场上1只怪兽送去墓地。这张卡的发动后，直到回合结束时自己不是昆虫族怪兽不能特殊召唤。
-- ②：这张卡在墓地存在的状态，自己场上的表侧表示的昆虫族同调怪兽被战斗·效果破坏的场合，把这张卡除外才能发动。从卡组把1张「一齐蜂起」加入手卡。
local s,id,o=GetID()
-- 注册卡片「武装蜂起」的卡名关联及2个效果：①卡的发动时从手卡·卡组特召低攻昆虫族（卡组特召则再送墓己方1只怪兽）并施加昆虫族特召自肃；②墓地存在时己方昆虫族同调怪兽被破坏的场合除外自身检索「一齐蜂起」。
function s.initial_effect(c)
	-- 记录卡片「武装蜂起」卡文记载了「一齐蜂起」(52838896)。
	aux.AddCodeList(c,52838896)
	-- 这个卡名的卡在1回合只能发动1张。①：从手卡·卡组把1只攻击力1000以下的昆虫族怪兽特殊召唤。这个效果从卡组特殊召唤的场合，再把自己场上1只怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 为卡片注册墓地存在检测辅助效果e0，用于确保②效果满足“这张卡在墓地存在的状态，怪兽被破坏的场合”的时序要求。
	local e0=aux.AddThisCardInGraveAlreadyCheck(c)
	-- ②：这张卡在墓地存在的状态，自己场上的表侧表示的昆虫族同调怪兽被战斗·效果破坏的场合，把这张卡除外才能发动。从卡组把1张「一齐蜂起」加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索"
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetLabelObject(e0)
	e2:SetCondition(s.thcon)
	-- 设置e2的发动代价为aux.bfgcost：将墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选攻击力1000以下且可以被特殊召唤的昆虫族怪兽。
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_INSECT) and c:IsAttackBelow(1000) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果e1的target函数：检查自己怪兽区空位以及手卡·卡组是否存在可特殊召唤的满足条件的昆虫族怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡或卡组中是否存在至少1只满足spfilter的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记本次连锁从自己手卡·卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end
-- 效果e1的处理函数：从手卡·卡组特殊召唤1只攻击力1000以下的昆虫族怪兽；若是从卡组特殊召唤，则再选择自己场上1只怪兽以效果送去墓地。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前自己主要怪兽区仍有至少1个空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向发动玩家tp发送提示（"请选择要特殊召唤的卡"）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让tp从自己卡组或手卡中选择1只满足spfilter的怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
		local tc=g:GetFirst()
		-- 若选中了怪兽tc，则将其以表侧表示特殊召唤到自己场上并确认特殊召唤成功。
		if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0
			and tc:IsSummonLocation(LOCATION_DECK) then
			-- 向发动玩家tp发送提示（"请选择要送去墓地的卡"）。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			-- 让tp从自己怪兽区选择1只可送去墓地的怪兽。
			local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_MZONE,0,1,1,nil)
			local gc=sg:GetFirst()
			if gc then
				-- 为选中的怪兽sg播放对象选择高亮提示动画。
				Duel.HintSelection(sg)
				-- 以效果原因将选中的怪兽gc送去墓地。
				Duel.SendtoGrave(gc,REASON_EFFECT)
			end
		end
	end
	-- 这张卡的发动后，直到回合结束时自己不是昆虫族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 【真实脚本缺陷·YGO393】将昆虫族特殊召唤自肃效果e1注册给发动玩家tp，持续至回合结束时。问题：注册前缺少`if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end`（或`if e:IsHasType(EFFECT_TYPE_ACTIVATE) then`）守卫。卡文规定自肃条件是「这张卡的发动后」，当此卡效果被其他卡片（如效果复制类怪兽/陷阱）仅复制效果而不作为魔法卡发动时，脚本仍会错误地对玩家施加直到回合结束的昆虫族特召自肃（违背相关官方FAQ fid=13398/22173原则）。修复：在创建并注册自肃效果e1前加上`if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end`。
	Duel.RegisterEffect(e1,tp)
end
-- 自肃目标过滤函数：禁止特殊召唤非昆虫族怪兽。
function s.splimit(e,c)
	return not c:IsRace(RACE_INSECT)
end
-- 效果e2的触发卡过滤函数：因战斗或效果破坏、同调怪兽、离场前在怪兽区表侧表示且种族含昆虫族，并排除造成该破坏的与e0记录冲突的同一效果。
function s.cfilter(c,se)
	return c:IsReason(REASON_BATTLE+REASON_EFFECT) and c:IsType(TYPE_SYNCHRO)
		and bit.band(c:GetPreviousRaceOnField(),RACE_INSECT)~=0 and c:IsPreviousPosition(POS_FACEUP)
		and c:IsPreviousLocation(LOCATION_MZONE) and (se==nil or c:GetReasonEffect()~=se)
end
-- 效果e2的发动条件：从e0取出记录的效果对象se，检查本次破坏事件组eg中是否存在除自身外满足cfilter的卡。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local se=e:GetLabelObject():GetLabelObject()
	return eg:IsExists(s.cfilter,1,e:GetHandler(),se)
end
-- 过滤函数：筛选卡名为「一齐蜂起」(52838896)且可以加入手卡的卡。
function s.thfilter(c)
	return c:IsCode(52838896) and c:IsAbleToHand()
end
-- 效果e2的target函数：检查卡组中是否存在「一齐蜂起」并登记检索加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1张满足thfilter的「一齐蜂起」。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记本次连锁从自己卡组将1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果e2的处理函数：从自己卡组选择1张「一齐蜂起」加入手卡并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家tp发送提示（"请选择要加入手牌的卡"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让tp从自己卡组选择1张「一齐蜂起」。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的「一齐蜂起」加入原持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的「一齐蜂起」。
		Duel.ConfirmCards(1-tp,g)
	end
end
