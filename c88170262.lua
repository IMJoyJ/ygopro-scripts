--キラーチューン・リミックス
-- 效果：
-- 「杀手级调整曲·混音手」＋调整1只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要对方的场上或墓地有调整存在，这张卡的攻击力上升1500。
-- ②：对方回合，把这张卡解放才能发动。从自己墓地选同调怪兽以外的2只调整，那之内的1只加入手卡，另1只特殊召唤。那之后，可以进行1只同调怪兽调整的同调召唤。
local s,id,o=GetID()
-- 初始化同调素材召唤手续、苏生限制，并注册①攻击力上升永续效果、②对方回合解放自身回收并特招调整后可追加同调召唤调整的诱发即时效果、③同调素材检查效果。
function s.initial_effect(c)
	-- 声明特定同调素材卡名列表，关联卡号16509007（「杀手级调整曲·混音手」）。
	aux.AddMaterialCodeList(c,16509007)
	-- 注册同调召唤手续：「杀手级调整曲·混音手」（16509007）＋调整怪兽1只以上。
	aux.AddSynchroMixProcedure(c,aux.FilterBoolFunction(Card.IsCode,16509007),nil,nil,aux.Tuner(nil),1,99)
	c:EnableReviveLimit()
	-- ①：只要对方的场上或墓地有调整存在，这张卡的攻击力上升1500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetCondition(s.atkcon)
	e1:SetValue(1500)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方回合，把这张卡解放才能发动。从自己墓地选同调怪兽以外的2只调整，那之内的1只加入手卡，另1只特殊召唤。那之后，可以进行1只同调怪兽调整的同调召唤。注：【真实缺陷 / YGO402】e2:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了+CATEGORY_TOHAND（尽管sptg中已正确登记CATEGORY_TOHAND），导致依赖IsHasCategory(CATEGORY_TOHAND)的判定无法识别此效果包含加入手卡操作，应改为e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- 注册EFFECT_MATERIAL_CHECK素材检查效果，用于检测这张卡同调召唤时使用的素材是否包含至少2只调整（系列联动脚本标记，卡文无直接对应文本）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_MATERIAL_CHECK)
	e3:SetValue(s.valcheck)
	c:RegisterEffect(e3)
end
-- 素材检查回调：若同调素材中存在至少2只调整怪兽，则为自身赋予不可无效、不可复制的标记效果（code 21142671），持续到回合结束。
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsType,2,nil,TYPE_TUNER) then
		-- 为自身注册code为21142671的特殊标记效果（用于其他卡或本卡同调素材联动判定，卡文无直接对应句子）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
		e1:SetCode(21142671)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- ①效果过滤函数：判定卡片是否为表侧表示（在墓地时IsFaceupEx兼容场上与墓地）的调整。
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsType(TYPE_TUNER)
end
-- ①效果Condition回调：检查对方场上或墓地是否存在至少1只调整。
function s.atkcon(e)
	-- 从对方怪兽区与墓地检查是否存在满足cfilter条件的调整。
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandler():GetControler(),0,LOCATION_MZONE+LOCATION_GRAVE,1,nil)
end
-- ②效果Condition回调：确认当前为对方回合。
function s.spcon(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判断当前回合玩家是否为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- ②效果Cost回调：检查这张卡自身能否解放，并在发动时将其解放作为代价。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将这张卡自身以代价原因（REASON_COST）解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- ②效果候选怪兽过滤：筛选墓地中同调怪兽以外的调整怪兽，且满足可特殊召唤或可加入手卡之一。
function s.thfilter(c,e,tp)
	return c:IsType(TYPE_TUNER) and not c:IsType(TYPE_SYNCHRO)
		and (c:IsCanBeSpecialSummoned(e,0,tp,false,false) or c:IsAbleToHand())
end
-- 组合合法性辅助函数：检查卡片c能否特殊召唤，且组g中除c外恰有1张卡能加入手卡。
function s.thfilter2(c,g,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and g:FilterCount(Card.IsAbleToHand,c)==1
end
-- 2张卡组合校验函数：判定选出的2只调整中至少有1只满足thfilter2（即能做到1只特招、另1只加入手卡）。
function s.sporthGroup(g,e,tp)
	return g:FilterCount(s.thfilter2,nil,g,e,tp)~=0
end
-- ②效果Target回调：计算解放这张卡后的可用怪兽区空位，检查墓地是否存在可组成1特招+1回收的2只非同调调整，并登记CATEGORY_SPECIAL_SUMMON与CATEGORY_TOHAND的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己墓地中满足thfilter条件的候选调整组g。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	-- 检查解放自身后怪兽区至少有1个空位，且候选组g存在满足sporthGroup的2只组合。
	if chk==0 then return Duel.GetMZoneCount(tp,c)>0 and g:CheckSubGroup(s.sporthGroup,2,2,e,tp) end
	-- 登记操作信息：本连锁预计从自己墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	-- 登记操作信息：本连锁预计从自己墓地将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 追加同调召唤过滤函数：筛选额外卡组中当前可进行同调召唤的同调调整怪兽。
function s.spfilter(c)
	return c:IsType(TYPE_TUNER) and c:IsSynchroSummonable(nil)
end
-- 选择加入手卡对象时的过滤函数：确保被选为加入手卡的卡c可加入手卡，且剩余1张卡可以特殊召唤。
function s.rthfilter(c,tp,e,g)
	return c:IsAbleToHand() and g:FilterCount(Card.IsCanBeSpecialSummoned,c,e,0,tp,false,false)==1
end
-- ②效果Operation回调：从墓地选2只符合条件的非同调调整，先选1只加入手卡并向对方确认，再把另1只特殊召唤；特招成功后可任选额外卡组1只同调调整进行同调召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 用aux.NecroValleyFilter包裹thfilter，获取自己墓地中当前不受王谷影响的候选调整组。
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
	-- 提示玩家从墓地选择2只调整作为处理目标。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	local sg=g:SelectSubGroup(tp,s.sporthGroup,false,2,2,e,tp)
	if sg then
		-- 提示玩家从选中的2只调整中选择要加入手卡的那1只。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local tc=sg:FilterSelect(tp,s.rthfilter,1,1,nil,tp,e,sg):GetFirst()
		-- 将选中的调整tc以效果原因加入手卡。注：【真实缺陷 / YGO402】发动型效果e2的Operation调用了Duel.SendtoHand且sptg中也已设置CATEGORY_TOHAND的操作信息，但第22行e2:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了+CATEGORY_TOHAND，会导致依赖e:IsHasCategory(CATEGORY_TOHAND)的判定失败，应补上+CATEGORY_TOHAND。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方展示确认加入手卡的那1张调整。
		Duel.ConfirmCards(1-tp,tc)
		sg:RemoveCard(tc)
		-- 将剩余的另1只调整表侧特殊召唤到自己怪兽区域，并判断是否特招成功。
		if Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 立刻刷新场地状态，使刚特殊召唤的怪兽能正确参与后续同调召唤判定。
			Duel.AdjustAll()
			-- 检查额外卡组是否存在当前可进行同调召唤的同调调整怪兽。
			if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil)
				-- 询问玩家是否进行同调怪兽调整的同调召唤。
				and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否同调召唤？"
				-- 中断当前效果使后续同调召唤视为与前步不同时处理（会影响时点）。
				Duel.BreakEffect()
				-- 重新获取额外卡组中当前可同调召唤的同调调整怪兽组exg。
				local exg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_EXTRA,0,nil)
				if exg:GetCount()>0 then
					-- 提示玩家从额外卡组选择要同调召唤的怪兽。
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
					local syg=exg:Select(tp,1,1,nil)
					-- 对玩家选出的同调调整怪兽执行同调召唤手续。
					Duel.SynchroSummon(tp,syg:GetFirst(),nil)
				end
			end
		end
	end
end
