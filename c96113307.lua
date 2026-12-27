--聖霊獣騎 レイラウタリ
-- 效果：
-- 效果怪兽3只以上
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：只要这张卡在怪兽区域存在，双方不能为让卡的效果发动而把卡解放。
-- ②：以自己的除外状态的1张「灵兽」卡为对象才能发动。那张卡回到手卡·额外卡组。那之后，可以进行手卡1只「灵兽」怪兽的召唤。
-- ③：对方回合，以自己场上1张「灵兽」卡和对方场上1张卡为对象才能发动。那些卡除外。
local s,id,o=GetID()
-- 初始化卡片连接召唤手续与三个效果：只要在怪兽区存在禁止双方为发动效果解放卡（①）、起动回收自己除外区灵兽卡并可选追加通常召唤（②）、对方回合二速除外双方场上各1张卡（③）。
function s.initial_effect(c)
	-- 定义连接召唤素材条件：需要至少3只效果怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),3)
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，双方不能为让卡的效果发动而把卡解放。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,1)
	e1:SetTarget(s.rellimit)
	c:RegisterEffect(e1)
	-- ②：以自己的除外状态的1张「灵兽」卡为对象才能发动。那张卡回到手卡·额外卡组。那之后，可以进行手卡1只「灵兽」怪兽的召唤。（注：结算函数 s.bsop 第66行存在 YGO101 真缺陷，详见该行注释。）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.bstg)
	e2:SetOperation(s.bsop)
	c:RegisterEffect(e2)
	-- ③：对方回合，以自己场上1张「灵兽」卡和对方场上1张卡为对象才能发动。那些卡除外。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.rmcon)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
end
-- 解放限制过滤回调：仅禁止作为卡的效果发动代价（REASON_COST）的解放行为。
function s.rellimit(e,c,tp,r)
	return r&REASON_COST~=0
end
-- 筛选②效果可作为对象的卡：自己除外区表侧表示（「除外状态」）且可回到手卡的「灵兽」卡（注：ocgcore 的 IsAbleToHand 对额外怪兽也会联动检查 IsAbleToDeck 与玩家回手限制）。
function s.bfilter(c)
	return c:IsSetCard(0xb5) and c:IsFaceup() and c:IsAbleToHand()
end
-- 筛选②效果可追加通常召唤的怪兽：手卡中可忽略通常召唤次数限制进行通常召唤的「灵兽」怪兽。
function s.sfilter(c)
	return c:IsSetCard(0xb5) and c:IsSummonable(true,nil)
end
-- ②效果的发动检测与取对象函数：校验并选择自己除外状态的1张「灵兽」卡作为对象，并依其能否回额外卡组分别登记操作信息。
function s.bstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.bfilter(chkc) end
	-- 发动条件预检：确认自己除外区存在至少1张符合条件的「灵兽」卡可作为对象。
	if chk==0 then return Duel.IsExistingTarget(s.bfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 提示己方玩家选择要返回手卡或额外卡组的对象卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)  --"请选择"
	-- 从自己除外区选择1张符合条件的表侧「灵兽」卡作为②效果的对象。
	local g=Duel.SelectTarget(tp,s.bfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	if tc:IsAbleToExtra() then
		-- 若对象卡可回到额外卡组，登记返回额外卡组（CATEGORY_TOEXTRA）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
	else
		-- 否则登记返回手卡（CATEGORY_TOHAND）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	end
end
-- ②效果的处理函数：将对象卡送回手卡或额外卡组，成功后可选在连锁结算后立即追加通常召唤1只手卡「灵兽」怪兽（注：第66行 Duel.SendtoHand 误传多余参数 SEQ_DECKSHUFFLE 导致 YGO101 真缺陷，详见该行注释）。
function s.bsop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与效果保持联系的对象卡。
	local tc=Duel.GetTargetsRelateToChain():GetFirst()
	if tc then
		-- 【真缺陷 / YGO101】尝试将对象卡送回持有者手卡（额外怪兽自动送回额外卡组）并判断是否成功；但误将 Duel.SendtoDeck 的4参数格式套用到 Duel.SendtoHand(targets,player,reason[,reason_player]) 上，多传了错域常量 SEQ_DECKSHUFFLE（值为2）。据 ocgcore 源码（libduel.cpp:626-650、common.h:71/162/167、operations.cpp:258-263/3940、effect.cpp:546-556）：第3参数 reason 实际收到2（数值恰好等于 REASON_RELEASE 而非 REASON_EFFECT=0x40），导致离区原因被错标为解放而非效果，影响 IsReason 判定与相关事件；第4参数 REASON_EFFECT（64）被当作可选 reason_player 传入（合法值为0/1），使 effect::is_target_player(64) 恒返回 false，绕过针对玩家的 EFFECT_CANNOT_TO_HAND/EFFECT_CANNOT_TO_DECK 限制检查并污染 reason_player。应删除多余参数改为 Duel.SendtoHand(tc,nil,REASON_EFFECT)>0。
		if Duel.SendtoHand(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
			-- 检查自己手卡中是否存在可忽略通常召唤次数限制进行通常召唤的「灵兽」怪兽。
			and Duel.IsExistingMatchingCard(s.sfilter,tp,LOCATION_HAND,0,1,nil)
			-- 询问己方玩家是否要进行手卡1只「灵兽」怪兽的追加通常召唤。
			and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then  --"是否把怪兽召唤？"
			-- 中断当前效果处理，使回手/回额外与后续通常召唤视为不同时处理（符合官方 FAQ 裁定）。
			Duel.BreakEffect()
			-- 提示己方玩家选择要进行通常召唤的怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
			-- 从自己手卡选择1只符合条件的「灵兽」怪兽。
			local sumc=Duel.SelectMatchingCard(tp,s.sfilter,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
			-- 若已选择怪兽，忽略每回合通常召唤次数限制并按通常召唤规则将其召唤。
			if sumc then Duel.Summon(tp,sumc,true,nil) end
		end
	end
end
-- ③效果的发动条件函数：限定仅在对方回合才能发动。
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方。
	return Duel.GetTurnPlayer()==1-tp
end
-- 筛选③效果己方侧可作为对象的卡：自己场上表侧表示且可被除外的「灵兽」卡。
function s.rmfilter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0xb5) and c:IsAbleToRemove()
end
-- ③效果的发动检测与取对象函数：不允许中途改选对象，并确认自己场上有可除外的表侧「灵兽」卡、对方场上有可除外的卡。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动条件预检（前半）：确认自己场上存在至少1张可作为对象除外的表侧「灵兽」卡。
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 发动条件预检（后半）：确认对方场上存在至少1张可作为对象除外的卡。
		and Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 提示己方玩家选择自己场上要除外的「灵兽」卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择自己场上1张表侧表示的「灵兽」卡作为③效果的对象。
	local g1=Duel.SelectTarget(tp,s.rmfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 提示己方玩家选择对方场上要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择对方场上1张卡作为③效果的对象。
	local g2=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
	g1:Merge(g2)
	-- 将已合并对方对象 g2 后的对象卡组 g1 登记为除外（CATEGORY_REMOVE）操作信息，数量为所选对象总数。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g1,g1:GetCount(),0,0)
end
-- ③效果的处理函数：将当前连锁中仍保持联系的对象卡全部表侧除外。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与效果保持联系的全部对象卡组（即使其中1张离场仍会处理另一张）。
	local tg=Duel.GetTargetsRelateToChain()
	if tg:GetCount()>0 then
		-- 以效果原因将对象卡组以表侧表示除外。
		Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
	end
end
