--アーマード・サイキッカー
-- 效果：
-- 自己场上有念动力族怪兽表侧表示存在的场合，这张卡可以不用解放作召唤。这张卡战斗破坏对方怪兽的场合，自己受到破坏怪兽的攻击力一半数值的伤害。并且可以再把持有受到的伤害数值以下的攻击力的1只怪兽从自己墓地特殊召唤。
function c62742651.initial_effect(c)
	-- 自己场上有念动力族怪兽表侧表示存在的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(62742651,0))  --"不用解放召唤"
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c62742651.ntcon)
	c:RegisterEffect(e1)
	-- 这张卡战斗破坏对方怪兽的场合，自己受到破坏怪兽的攻击力一半数值的伤害。并且可以再把持有受到的伤害数值以下的攻击力的1只怪兽从自己墓地特殊召唤。（【脚本缺陷/YGO265】e2:SetCategory未声明CATEGORY_GRAVE_SPSUMMON且damtg未调用SetOperationInfo标注LOCATION_GRAVE，会导致《屋敷童》等无法正常连锁）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(62742651,1))  --"伤害"
	e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetCondition(c62742651.damcon)
	e2:SetTarget(c62742651.damtg)
	e2:SetOperation(c62742651.damop)
	c:RegisterEffect(e2)
end
-- 不用解放召唤的条件过滤函数：筛选表侧表示的念动力族怪兽。
function c62742651.ntfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_PSYCHO)
end
-- 不用解放召唤规则的判定函数：检查无需解放时自身等级5以上、怪兽区有空位且自己场上有表侧表示念动力族怪兽。
function c62742651.ntcon(e,c,minc)
	if c==nil then return true end
	-- 检查无需解放（minc==0）、自身等级为5以上且自己怪兽区域有可用空位。
	return minc==0 and c:IsLevelAbove(5) and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己怪兽区域是否存在至少1只表侧表示的念动力族怪兽。
		and Duel.IsExistingMatchingCard(c62742651.ntfilter,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
-- 伤害与特召诱发效果的发动条件：确认自身仍与本次战斗关联且战斗破坏的目标是怪兽。
function c62742651.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsRelateToBattle() and c:GetBattleTarget():IsType(TYPE_MONSTER)
end
-- 伤害与特召诱发效果的target函数：计算战斗破坏怪兽攻击力一半的数值（低于0则取0）并设置伤害参数与操作信息。（注：此处缺失了针对墓地特召的SetOperationInfo标注）
function c62742651.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local bc=e:GetHandler():GetBattleTarget()
	local dam=math.floor(bc:GetAttack()/2)
	if dam<0 then dam=0 end
	-- 将计算出的伤害数值设为当前连锁的目标参数。
	Duel.SetTargetParam(dam)
	-- 设置当前连锁的伤害操作信息（对象玩家为自己，伤害量为dam）。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,dam)
end
-- 墓地特召过滤函数：筛选攻击力在受到伤害数值以下且能被当前效果特殊召唤的怪兽。
function c62742651.spfilter(c,e,tp,atk)
	return c:IsAttackBelow(atk) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果处理函数：先给自己造成伤害，若实际受到伤害且有空位，则可从自己墓地选1只攻击力不高于该伤害值的怪兽表侧表示特殊召唤。
function c62742651.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的目标参数中读取预定的伤害数值。
	local dam=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 以效果原因给自己造成伤害；若实际受到伤害不为0且自己怪兽区仍有空位则继续后续处理。
	if Duel.Damage(tp,dam,REASON_EFFECT)~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 获取自己墓地中满足攻击力条件且不受「王家长眠之谷」影响的怪兽组。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c62742651.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp,dam)
		-- 判断墓地中存在符合条件的怪兽，并询问玩家是否进行特殊召唤。
		if g:GetCount()~=0 and Duel.SelectYesNo(tp,aux.Stringid(62742651,2)) then  --"是否要特殊召唤？"
			-- 中断当前效果，使之后的特殊召唤处理与前面的伤害处理视为不同时处理。
			Duel.BreakEffect()
			-- 向玩家发送“请选择要特殊召唤的卡”的选卡提示消息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将所选怪兽表侧表示特殊召唤到自己场上。【真实脚本缺陷/YGO265】本效果处理中包含非取对象从墓地特殊召唤怪兽，但e2未声明CATEGORY_GRAVE_SPSUMMON，且damtg中未调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)标注墓地特召信息；实际影响是《屋敷童》《闭锁世界的冥神》等无法正常连锁；正确做法是在e2:SetCategory中加入CATEGORY_GRAVE_SPSUMMON，并在damtg中补充对应SetOperationInfo。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
