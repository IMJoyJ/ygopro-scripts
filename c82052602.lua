--ガガガバック
-- 效果：
-- 自己场上的名字带有「我我我」的怪兽被战斗破坏送去墓地的回合才能发动。这个回合被战斗破坏的怪兽尽可能从自己墓地表侧守备表示特殊召唤。那之后，这个效果特殊召唤的怪兽每有1只，自己受到600分伤害。「我我我回归」在1回合只能发动1张。
function c82052602.initial_effect(c)
	-- 自己场上的名字带有「我我我」的怪兽被战斗破坏送去墓地的回合才能发动。这个回合被战斗破坏的怪兽尽可能从自己墓地表侧守备表示特殊召唤。那之后，这个效果特殊召唤的怪兽每有1只，自己受到600分伤害。「我我我回归」在1回合只能发动1张。【缺陷 YGO402】e1:SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_DAMAGE（尽管 target 已设置了 CATEGORY_DAMAGE 操作信息，且效果必定包含伤害），导致依赖 GetCategory/IsHasCategory 检测伤害效果的判定会漏判，正确写法应为 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCondition(c82052602.condition)
	e1:SetTarget(c82052602.target)
	e1:SetOperation(c82052602.activate)
	c:RegisterEffect(e1)
	if not c82052602.global_check then
		c82052602.global_check=true
		c82052602[0]=false
		c82052602[1]=false
		-- 记录本回合内自己场上的「我我我」怪兽是否被战斗破坏送去墓地的全局监听效果
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_BATTLE_DESTROYED)
		ge1:SetOperation(c82052602.checkop)
		-- 将战斗破坏监测效果注册到全局环境
		Duel.RegisterEffect(ge1,0)
		-- 在每回合抽卡阶段开始时重置本回合「我我我」怪兽被战破标志的全局效果
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge2:SetOperation(c82052602.clear)
		-- 将回合重置监测效果注册到全局环境
		Duel.RegisterEffect(ge2,0)
	end
end
-- 遍历战破事件卡片组，若为原控制者自己场上且被战斗破坏送入自己墓地的「我我我」怪兽，则将其控制者的本回合标志设为true
function c82052602.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	while tc do
		if tc:IsSetCard(0x54) and tc:IsLocation(LOCATION_GRAVE) and tc:IsReason(REASON_BATTLE)
			and tc:GetControler()==tc:GetPreviousControler() then
			c82052602[tc:GetControler()]=true
		end
		tc=eg:GetNext()
	end
end
-- 抽卡阶段开始时将双方的本回合战破标志重置为false
function c82052602.clear(e,tp,eg,ep,ev,re,r,rp)
	c82052602[0]=false
	c82052602[1]=false
end
-- 筛选本回合因战斗破坏进入墓地且可以表侧守备表示特殊召唤的怪兽
function c82052602.filter(c,id,e,tp)
	return c:IsReason(REASON_BATTLE) and c:GetTurnID()==id and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 检查发动条件：本回合自己场上有「我我我」怪兽被战破送墓且本回合尚未发动过同名卡
function c82052602.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认全局战破标志为true且玩家本回合未带有82052602发动次数标识
	return c82052602[tp] and Duel.GetFlagEffect(tp,82052602)==0
end
-- 效果对象检查与信息设置：确认自己怪兽区有空位且墓地有满足条件的怪兽，登记特召与伤害操作信息及本回合发动标识
function c82052602.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只本回合被战破且可表侧守备特召的怪兽
		and Duel.IsExistingMatchingCard(c82052602.filter,tp,LOCATION_GRAVE,0,1,nil,Duel.GetTurnCount(),e,tp) end
	-- 设置特殊召唤操作信息，预计从自己墓地特殊召唤怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	-- 设置伤害操作信息，预计给予自己效果伤害（但 e1:SetCategory 漏写了 CATEGORY_DAMAGE）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,0)
	-- 为发动者注册本回合「我我我回归」已发动的标识效果（1回合只能发动1张）
	Duel.RegisterFlagEffect(tp,82052602,RESET_PHASE+PHASE_END,0,1)
end
-- 效果处理：尽可能从自己墓地表侧守备表示特殊召唤本回合被战破的怪兽，之后按特召数量每只给予自己600伤害
function c82052602.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选取尽可能多（数量受空位及青眼精灵龙限制）的符合条件怪兽
	local g=Duel.SelectMatchingCard(tp,c82052602.filter,tp,LOCATION_GRAVE,0,ft,ft,nil,Duel.GetTurnCount(),e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 中断效果处理，使后续的效果伤害与特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 给予自己等于所选特殊召唤怪兽数量×600的效果伤害；【真实缺陷 YGO402】此处调用了 Duel.Damage 但 e1:SetCategory 未包含 CATEGORY_DAMAGE，与 target 中已设置的 CATEGORY_DAMAGE 操作信息不一致，会导致检测伤害效果分类的效果漏判，应在 e1 补全 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
		Duel.Damage(tp,g:GetCount()*600,REASON_EFFECT)
	end
end
