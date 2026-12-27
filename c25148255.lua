--ジャンク・アンカー
-- 效果：
-- 这张卡可以作为「同调士」调整的代替而成为同调素材。
-- ①：1回合1次，丢弃1张手卡，以调整以外的自己墓地1只「废品」怪兽为对象才能发动。那只怪兽特殊召唤，只用那只怪兽和这张卡为素材，把以「同调士」调整为素材的1只同调怪兽同调召唤。那个时候的同调素材怪兽不去墓地而除外。
function c25148255.initial_effect(c)
	-- ①：1回合1次，丢弃1张手卡，以调整以外的自己墓地1只「废品」怪兽为对象才能发动。那只怪兽特殊召唤，只用那只怪兽和这张卡为素材，把以「同调士」调整为素材的1只同调怪兽同调召唤。那个时候的同调素材怪兽不去墓地而除外。（注：mfilter调用scfilter时漏传tp导致严重错判空位缺陷，见id=6/id=7。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25148255,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c25148255.sccost)
	e1:SetTarget(c25148255.sctg)
	e1:SetOperation(c25148255.scop)
	c:RegisterEffect(e1)
	-- 这张卡可以作为「同调士」调整的代替而成为同调素材。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(20932152)
	c:RegisterEffect(e2)
end
-- ①效果的cost函数sccost：确认手卡有至少1张可丢弃的卡，并丢弃1张手卡作为发动代价。
function c25148255.sccost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时，确认自己手卡存在至少1张可丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 以cost原因让玩家从手卡选择并丢弃1张可丢弃的卡。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST)
end
-- 定义①效果的墓地目标过滤函数mfilter：检查调整以外的「废品」怪兽能否特召，以及与自身组成素材后额外卡组是否有可同调召唤的「同调士」素材同调怪兽。【严重真实缺陷 / LUA110】第30行调用scfilter时漏传第3个参数tp，致使检查玩家0的额外怪兽格而非当前玩家tp的格子。
function c25148255.mfilter(c,e,tp,mc)
	local mg=Group.FromCards(c,mc)
	return c:IsSetCard(0x43) and not c:IsType(TYPE_TUNER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 【严重真实缺陷 / LUA110】此处调用 Duel.IsExistingMatchingCard(c25148255.scfilter,tp,LOCATION_EXTRA,0,1,nil,mg) 漏传了 scfilter 的第3个必用参数 tp！据 ocgcore/libduel.cpp:2085-2093，Duel.GetLocationCountFromEx(nil,nil,mg,c) 对 nil 调用 lua_tointeger 会静默返回 0 而不报错，并通过 playerid 合法性检查，导致后攻玩家（tp==1）发动检测时错误检查玩家0（先攻方）的额外怪兽区可用格数：玩家0满格时玩家1无法发动，玩家0有空位而玩家1满格时玩家1却会误发动并空放！应在末尾补传 tp：...,1,nil,mg,tp)。
		and Duel.IsExistingMatchingCard(c25148255.scfilter,tp,LOCATION_EXTRA,0,1,nil,mg)
end
-- 定义额外卡组同调怪兽过滤函数scfilter(c,mg,tp)：筛选素材记述含「同调士」(0x1017)、可用mg同调召唤且对玩家tp有可用额外怪兽区空位的同调怪兽。
function c25148255.scfilter(c,mg,tp)
	-- 判定候选同调怪兽素材记述含「同调士」(0x1017)、可仅用mg进行同调召唤，且在mg离场后玩家tp仍有可用的额外怪兽区空格。
	return aux.IsMaterialListSetCard(c,0x1017) and c:IsSynchroSummonable(nil,mg) and Duel.GetLocationCountFromEx(tp,tp,mg,c)>0
end
-- ①效果的target函数：验证目标合法性，并检查本回合能否进行2次特召、主要怪兽区有空位及墓地存在符合mfilter条件的怪兽。
function c25148255.sctg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c25148255.mfilter(chkc,e,tp,c) end
	-- 检查玩家本回合是否可以进行至少2次特殊召唤（先苏生墓地怪兽，再进行同调召唤）。
	if chk==0 then return Duel.IsPlayerCanSpecialSummonCount(tp,2)
		-- 检查自己主要怪兽区是否至少有1个空位用于特殊召唤墓地目标。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足mfilter条件的怪兽可取为对象。
		and Duel.IsExistingTarget(c25148255.mfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,c) end
	-- 向自己发送选择要作为同调素材的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)  --"请选择要作为同调素材的卡"
	-- 让玩家从自己墓地选择1只满足mfilter条件的怪兽作为效果对象。
	Duel.SelectTarget(tp,c25148255.mfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,c)
	-- 设置本次连锁包含从自己额外卡组特殊召唤1只怪兽的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的operation函数：特召墓地对象后刷新场地状态，确认自身与对象都在场上后从额外卡组选1只符合scfilter条件的同调怪兽，给两只素材挂上离场除外重定向效果并执行同调召唤。
function c25148255.scop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否仍有空位，没有则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local c=e:GetHandler()
	-- 获取①效果在发动时所选取的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果关联并尝试表侧特殊召唤到自己场上；若不关联或特召失败则直接结束处理。
	if not tc:IsRelateToEffect(e) or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 调用Duel.AdjustAll()立即刷新场地状态，使特召怪兽的状态与永续效果即时生效以便随后判定同调召唤。
	Duel.AdjustAll()
	local mg=Group.FromCards(c,tc)
	if mg:FilterCount(Card.IsLocation,nil,LOCATION_MZONE)<2 then return end
	-- 以当前场上的两只怪兽mg与正确传入的tp获取额外卡组所有满足scfilter条件的同调怪兽（注意此处传了tp，与第30行漏传形成对比）。
	local g=Duel.GetMatchingGroup(c25148255.scfilter,tp,LOCATION_EXTRA,0,nil,mg,tp)
	if g:GetCount()>0 then
		-- 向自己发送选择要特殊召唤的怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 那个时候的同调素材怪兽不去墓地而除外。
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		c:RegisterEffect(e1,true)
		local e2=e1:Clone()
		tc:RegisterEffect(e2,true)
		-- 仅以mg（这张卡与苏生的怪兽）为同调素材，执行所选同调怪兽的同调召唤手续。
		Duel.SynchroSummon(tp,sg:GetFirst(),nil,mg)
	end
end
