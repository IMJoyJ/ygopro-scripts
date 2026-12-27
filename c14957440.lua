--落魂
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要自己场上有调整以外的怪兽存在，对方不能选择这张卡作为攻击对象。
-- ②：怪兽从场上送去对方墓地的场合发动。给这张卡放置1个落魂指示物。那之后，把最多有这张卡的落魂指示物数量的「落魂衍生物」（兽族·地·1星·攻/守?）在自己场上特殊召唤。这衍生物的等级上升这张卡的落魂指示物数量的数值，攻击力·守备力变成那等级×500。
function c14957440.initial_effect(c)
	c:EnableCounterPermit(0x59,LOCATION_MZONE)
	-- ①：只要自己场上有调整以外的怪兽存在，对方不能选择这张卡作为攻击对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c14957440.atklm)
	-- 设定不能成为攻击对象的值函数为 aux.imval1（对手怪兽未免疫此效果时不能选择本卡为攻击对象）
	e1:SetValue(aux.imval1)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：怪兽从场上送去对方墓地的场合发动。给这张卡放置1个落魂指示物。那之后，把最多有这张卡的落魂指示物数量的「落魂衍生物」（兽族·地·1星·攻/守?）在自己场上特殊召唤。（注：e2 漏设 CATEGORY_SPECIAL_SUMMON，第50行 AddCounter~=0 恒真，且衍生物攻守漏算基础等级1）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(14957440,0))
	e2:SetCategory(CATEGORY_COUNTER+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,14957440)
	e2:SetCondition(c14957440.tkcon)
	e2:SetTarget(c14957440.tktg)
	e2:SetOperation(c14957440.tkop)
	c:RegisterEffect(e2)
end
c14957440.mentioned_counter={
	[0x59]=true,
}
-- ①效果的过滤函数：判定自己怪兽区存在里侧怪兽或表侧非调整怪兽
function c14957440.atkfilter(c)
	return c:IsFacedown() or c:IsFaceup() and not c:IsType(TYPE_TUNER)
end
-- ①效果的适用条件函数：检查自己怪兽区是否至少有1只满足 atkfilter 的怪兽
function c14957440.atklm(e)
	-- 查询本卡控制者自己怪兽区是否存在调整以外的怪兽（含里侧表示怪兽）
	return Duel.IsExistingMatchingCard(c14957440.atkfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- ②效果的触发卡过滤函数：须为从怪兽区送去指定玩家（对方）墓地的怪兽
function c14957440.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsType(TYPE_MONSTER)
end
-- ②效果的发动条件函数：检查送墓事件组 eg 中是否存在从怪兽区送去对方（1-tp）墓地的怪兽
function c14957440.tkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c14957440.cfilter,1,nil,1-tp)
end
-- ②效果的目标检查与信息申报函数：发动时检查是否能放置落魂指示物并申报指示物操作信息（未同时申报 CATEGORY_SPECIAL_SUMMON/CATEGORY_TOKEN）
function c14957440.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanAddCounter(0x59,1) end
	-- 申报效果操作信息：预计放置1个落魂指示物（未包含后续特殊召唤衍生物的 CATEGORY_SPECIAL_SUMMON/CATEGORY_TOKEN）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- ②效果的处理函数：先尝试给自身放1个落魂指示物，其后按指示物数量上限分步特召「落魂衍生物」并修改其等级与攻守（注：存在第50行 AddCounter~=0 恒真与第65-76行攻守漏算基础等级1两处缺陷）
function c14957440.tkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己主要怪兽区当前的可用空位数量 ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 【脚本缺陷(LUA109)】Card.AddCounter 在 ocgcore(libcard.cpp:2957) 返回布尔值而非整数；Lua 中 false~=0 恒为 true，导致即使放置指示物失败（如受限/免疫/离场）仍会错误进入后续特召分支，应去除 ~=0 改为 e:GetHandler():AddCounter(0x59,1)
	if e:GetHandler():AddCounter(0x59,1)~=0 and ft>0
		-- 检查自己是否可以特殊召唤「落魂衍生物」（14957441，兽族·地·1星·表侧表示）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,14957441,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_BEAST,ATTRIBUTE_EARTH) then
		-- 插入效果中断点（Duel.BreakEffect），使放置指示物与后续特殊召唤衍生物视为不同时处理
		Duel.BreakEffect()
		local ct=c:GetCounter(0x59)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		if ct>ft then ct=ft end
		while ct>0 do
			-- 创建1张属于自己的「落魂衍生物」（14957441）卡片实例
			local token=Duel.CreateToken(tp,14957441)
			-- 这衍生物的等级上升这张卡的落魂指示物数量的数值（基础等级1+指示物数）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_LEVEL)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
			e1:SetValue(c:GetCounter(0x59))
			token:RegisterEffect(e1)
			-- 对应卡文「攻击力……变成那等级×500」，但【脚本疑似缺陷】此处直接用 c:GetCounter(0x59)*500 计算，漏加了衍生物自身基础等级1（例如1个指示物时等级变为2，攻守应为1000而非脚本计算的500）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_SET_ATTACK)
			e2:SetValue(c:GetCounter(0x59)*500)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
			token:RegisterEffect(e2)
			-- 对应卡文「……守备力变成那等级×500」，但【脚本疑似缺陷】此处直接用 c:GetCounter(0x59)*500 计算，漏加了衍生物自身基础等级1（例如1个指示物时等级变为2，攻守应为1000而非脚本计算的500）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_SET_DEFENSE)
			e3:SetValue(c:GetCounter(0x59)*500)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
			token:RegisterEffect(e3)
			-- 将生成的衍生物表侧表示分步特殊召唤到自己场上；另注【YGO402】e2 的 SetCategory 仅设置了 CATEGORY_COUNTER+CATEGORY_TOKEN，漏掉了 CATEGORY_SPECIAL_SUMMON，会导致 IsHasCategory(CATEGORY_SPECIAL_SUMMON) 类检测无法识别此效果
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
			ct=ct-1
			-- 若仍可继续召唤更多衍生物，则询问玩家是否继续特殊召唤，选否则将剩余次数清零以结束循环
			if ct>0 and not Duel.SelectYesNo(tp,aux.Stringid(14957440,1)) then ct=0 end  --"是否继续特殊召唤？"
		end
		-- 结束分步特殊召唤流程，统一结算全部衍生物的特殊召唤成功时点
		Duel.SpecialSummonComplete()
	end
end
