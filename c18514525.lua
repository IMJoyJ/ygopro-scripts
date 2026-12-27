--プランキッズ・ロケット
-- 效果：
-- 「调皮宝贝」怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡融合召唤成功的场合才能发动。这个回合这张卡攻击力下降1000，并且也能直接攻击。
-- ②：把这张卡解放，以融合怪兽以外的自己墓地2只「调皮宝贝」怪兽为对象才能发动（同名卡最多1张）。那些怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。
function c18514525.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义融合召唤手续：「调皮宝贝」怪兽×2（辅助函数允许使用融合替代素材特性）
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x120),2,true)
	-- 效果①：这个卡名的①②的效果1回合各能使用1次。①：这张卡融合召唤成功的场合才能发动。这个回合这张卡攻击力下降1000，并且也能直接攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(18514525,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,18514525)
	e1:SetCondition(c18514525.atkcon)
	e1:SetOperation(c18514525.atkop)
	c:RegisterEffect(e1)
	-- 效果②：这个卡名的①②的效果1回合各能使用1次。②：把这张卡解放，以融合怪兽以外的自己墓地2只「调皮宝贝」怪兽为对象才能发动（同名卡最多1张）。那些怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(18514525,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,18514526)
	e2:SetCost(c18514525.spcost)
	e2:SetTarget(c18514525.sptg)
	e2:SetOperation(c18514525.spop)
	c:RegisterEffect(e2)
end
-- 判断①效果的发动条件：自身必须是通过融合召唤出场的
function c18514525.atkcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 执行①效果处理：若自身仍表侧表示且与效果有关联，则令攻击力下降1000并在未受攻守倒置（如天邪鬼的诅咒）影响时赋予本回合直接攻击能力。【真缺陷】第38行多写了 or atk<1000 then return end，违背官方补充裁定（处理时攻击力低于1000仍应适用降攻与直接攻击）；且第43行降攻效果缺失 RESET_DISABLE（详见第43行诊断）。
function c18514525.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local atk=c:GetAttack()
	if c:IsFacedown() or not c:IsRelateToEffect(e) or atk<1000 then return end
	-- 这个回合这张卡攻击力下降1000
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-1000)
	-- 【真缺陷/YGO401】e1为仅作用于自身的攻击力变化效果（EFFECT_TYPE_SINGLE且owner==handler），缺少+RESET_DISABLE。按官方FAQ 18191及本卡专属FAQ fid=162，本卡被技能抽取/无限泡影/效果遮蒙者等无效后下降的1000攻击力会恢复，且临时无效结束后不应回弹下降；缺少RESET_DISABLE会导致临时无效结束（或技能抽取离场）时攻击力错误地再次下降1000。应改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
	if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) then
		-- 并且也能直接攻击。（若未受攻守倒置效果影响，则赋予EFFECT_FLAG_CANNOT_DISABLE，使被技能抽取等无效后仍保留本回合直接攻击能力，符合官方FAQ fid=162。）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DIRECT_ATTACK)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- 过滤器：筛选我方场上表侧表示或墓地内、可作为代价除外且带有卡号25725326提供的替代解放效果的卡
function c18514525.excostfilter(c,tp)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsAbleToRemoveAsCost() and c:IsHasEffect(25725326,tp)
end
-- 代价合法性检查：假设该卡被解放/除外后，我方怪兽区域可用格子需大于1，且移除该卡后墓地可选的不重复卡名目标怪兽数量至少为2
function c18514525.costfilter(c,tp,g)
	local tg=g:Clone()
	tg:RemoveCard(c)
	-- 检查腾出该卡位置后是否有超过1个怪兽区空位，且剩余苏生候选的卡名种类不少于2种
	return Duel.GetMZoneCount(tp,c)>1 and tg:GetClassCount(Card.GetCode)>=2
end
-- 执行②效果的代价支付：收集自身与可代替解放除外的候选卡，校验未受青眼精灵龙限制且满足苏生条件；若候选多于1张则供玩家选择，随后除外代替卡（消耗其次数）或解放目标卡作为代价
function c18514525.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(0)
	-- 获取我方场上与墓地中可用来代替解放除外的「卡号25725326」相关卡片组
	local g=Duel.GetMatchingGroup(c18514525.excostfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil,tp)
	-- 获取我方墓地中所有符合②效果苏生与取对象条件的怪兽组
	local tg=Duel.GetMatchingGroup(c18514525.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if e:GetHandler():IsReleasable() then g:AddCard(e:GetHandler()) end
	if chk==0 then
		e:SetLabel(100)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		return not Duel.IsPlayerAffectedByEffect(tp,59822133) and g:IsExists(c18514525.costfilter,1,nil,tp,tg)
	end
	local cg=g:Filter(c18514525.costfilter,nil,tp,tg)
	local tc
	if #cg>1 then
		-- 向我方提示选择要解放或代替解放除外的卡（引用卡号25725326的第0号提示文本）
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(25725326,0))  --"请选择要解放或代替解放除外的卡"
		tc=cg:Select(tp,1,1,nil):GetFirst()
	else
		tc=cg:GetFirst()
	end
	local te=tc:IsHasEffect(25725326,tp)
	if te then
		te:UseCountLimit(tp)
		-- 以替代解放为理由将所选卡表侧表示除外作为代价
		Duel.Remove(tc,POS_FACEUP,REASON_COST+REASON_REPLACE)
	else
		-- 将所选卡（通常为自身）解放作为发动代价
		Duel.Release(tc,REASON_COST)
	end
end
-- 苏生目标过滤器：融合怪兽以外的「调皮宝贝」怪兽，且能成为该效果的对象并可被特殊召唤
function c18514525.spfilter(c,e,tp)
	return c:IsSetCard(0x120) and not c:IsType(TYPE_FUSION)
		and c:IsCanBeEffectTarget(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的Target处理：通过e:GetLabel()==100承接spcost的合法性校验，在墓地选取2只卡名不同的合格怪兽作为对象并登记特殊召唤操作信息
function c18514525.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return e:GetLabel()==100 end
	e:SetLabel(0)
	-- 获取我方墓地中符合②效果苏生条件的全部怪兽
	local g=Duel.GetMatchingGroup(c18514525.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	-- 向我方提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从合格怪兽组中强制选取2只卡名互不相同的怪兽
	local g1=g:SelectSubGroup(tp,aux.dncheck,false,2,2)
	-- 将选出的2只怪兽设为本连锁的对象
	Duel.SetTargetCard(g1)
	-- 登记本次连锁涉及特殊召唤2只对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g1,2,0,0)
end
-- 执行②效果处理：筛选仍与效果关联的对象怪兽，结合怪兽区空位与青眼精灵龙限制（若空位小于数量则供玩家任选）分步表侧表示特殊召唤，并给每只赋予本回合不能攻击的限制
function c18514525.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取我方怪兽区域当前的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 读取本连锁中登记的对象卡片组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local g=tg:Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if g:GetCount()==0 or ft<=0 or (g:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133)) then return end
	if ft<g:GetCount() then
		-- 当可用怪兽区空位少于待苏生对象数时，向我方提示选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		g=g:Select(tp,ft,ft,nil)
	end
	local tc=g:GetFirst()
	while tc do
		-- 分步将当前怪兽表侧表示特殊召唤至我方场上，成功则为其注册不能攻击效果
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽在这个回合不能攻击。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
		end
		tc=g:GetNext()
	end
	-- 完成分步特殊召唤流程并触发相关召唤成功时点
	Duel.SpecialSummonComplete()
end
