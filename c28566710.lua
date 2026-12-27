--ラストバトル！
-- 效果：
-- 自己的基本分1000分以下时，在对方的回合才能发动。选择自己的场上的1只怪兽，双方的其他的场上和手上的卡全部送去墓地。之后，对方从卡组选择1只怪兽攻击表示特殊召唤并进行战斗（玩家的战斗伤害为0）。回合结束时场上还存在怪兽的玩家获得决斗的胜利。其他的情况算平局。
function c28566710.initial_effect(c)
	-- 自己的基本分1000分以下时，在对方的回合才能发动。选择自己的场上的1只怪兽，双方的其他的场上和手上的卡全部送去墓地。之后，对方从卡组选择1只怪兽攻击表示特殊召唤并进行战斗（玩家的战斗伤害为0）。回合结束时场上还存在怪兽的玩家获得决斗的胜利。其他的情况算平局。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_STANDBY_PHASE)
	e1:SetCondition(c28566710.condition)
	e1:SetTarget(c28566710.target)
	e1:SetOperation(c28566710.operation)
	c:RegisterEffect(e1)
end
-- 判断发动条件：自己的基本分1000以下且当前为对方回合
function c28566710.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己LP不超过1000且回合玩家不是自己
	return Duel.GetLP(tp)<=1000 and Duel.GetTurnPlayer()~=tp
end
-- 目标函数：确认自己怪兽区有怪兽且对方可以进行特殊召唤，并设置从对方卡组特殊召唤的操作信息
function c28566710.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域至少存在1只怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(nil,tp,LOCATION_MZONE,0,1,nil)
		-- 检查对方玩家(1-tp)当前能否进行特殊召唤
		and Duel.IsPlayerCanSpecialSummon(1-tp) end
	-- 设置操作信息：预计从对方卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,1-tp,LOCATION_DECK)
end
-- 定义特殊召唤过滤条件：可以以表侧攻击表示特殊召唤的怪兽（注：此处传入的召唤玩家参数为tp而非1-tp）
function c28566710.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- 处理函数：自己选1只场上怪兽保留，将双方其余场上与手卡全部送去墓地；之后对方从卡组特召1只怪兽攻击表示并令其与保留怪兽战斗（双方战斗伤害为0），并注册回合结束时的胜负判定效果
function c28566710.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要保留在场上的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家tp从自己怪兽区选择1只怪兽
	local tg=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=tg:GetFirst()
	-- 获取双方手卡、怪兽区及魔法与陷阱区的全部卡片（0xe为LOCATION_HAND+LOCATION_MZONE+LOCATION_SZONE）
	local hg=Duel.GetFieldGroup(tp,0xe,0xe)
	if tc then hg:RemoveCard(tc) end
	-- [确认缺陷/YGO402] 将除保留怪兽外的双方场上与手卡全部以效果送去墓地；但e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏掉了CATEGORY_TOGRAVE（且target中也未设置CATEGORY_TOGRAVE的SetOperationInfo），导致依赖Category判定或AI识别的效果可能无法识别此卡包含送去墓地效果，正确写法应补充CATEGORY_TOGRAVE
	Duel.SendtoGrave(hg,REASON_EFFECT)
	-- 提示对方(1-tp)选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让对方从卡组选择1只满足spfilter条件的怪兽
	local g=Duel.SelectMatchingCard(1-tp,c28566710.spfilter,1-tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local sc=g:GetFirst()
	if sc then
		-- 中断当前效果，使之后的特殊召唤视为与送去墓地不同时处理
		Duel.BreakEffect()
		-- 由对方将选中的怪兽以表侧攻击表示特殊召唤到对方场上
		Duel.SpecialSummon(sc,0,1-tp,1-tp,false,false,POS_FACEUP_ATTACK)
		-- （玩家的战斗伤害为0）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
		e1:SetTargetRange(1,1)
		e1:SetReset(RESET_CHAIN)
		-- 为玩家tp注册双方战斗伤害为0的全局效果e1（持续到当前连锁结束）
		Duel.RegisterEffect(e1,tp)
		-- 若自己选中的保留怪兽tc存在，则强制令对方特召的sc攻击tc并进行战斗伤害计算
		if tc then Duel.CalculateDamage(sc,tc) end
	end
	-- 回合结束时场上还存在怪兽的玩家获得决斗的胜利。其他的情况算平局。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetOperation(c28566710.checkop)
	-- 为玩家tp注册结束阶段进行胜负判定的全局持续效果e1
	Duel.RegisterEffect(e1,tp)
end
-- 检查结束阶段双方怪兽区怪兽数量，只有一方有怪兽则该方获胜，否则平局
function c28566710.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取玩家0怪兽区域的怪兽数量
	local t1=Duel.GetFieldGroupCount(0,LOCATION_MZONE,0)
	-- 获取玩家1怪兽区域的怪兽数量
	local t2=Duel.GetFieldGroupCount(1,LOCATION_MZONE,0)
	if t1>0 and t2==0 then
		-- 令玩家0以特殊胜利方式(0x16)获得决斗胜利
		Duel.Win(0,0x16)
	elseif t2>0 and t1==0 then
		-- 令玩家1以特殊胜利方式(0x16)获得决斗胜利
		Duel.Win(1,0x16)
	else
		-- 判定为平局（PLAYER_NONE）
		Duel.Win(PLAYER_NONE,0x16)
	end
end
