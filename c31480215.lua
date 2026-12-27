--幻獣機ウォーブラン
-- 效果：
-- 这张卡作为机械族怪兽的同调召唤的素材送去墓地的场合，把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。这个效果适用过的回合，自己不能把风属性以外的怪兽特殊召唤。只要自己场上有衍生物存在，这张卡不会被战斗以及效果破坏。此外，把自己场上1只名字带有「幻兽机」的怪兽解放才能发动。这张卡的等级上升1星。「幻兽机 暴风雪莺」的效果1回合只能发动1次。
function c31480215.initial_effect(c)
	-- 只要自己场上有衍生物存在，这张卡不会被战斗以及效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	-- 设置永续抗性条件aux.tkfcon：自己场上必须存在衍生物
	e1:SetCondition(aux.tkfcon)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e2)
	-- 这张卡作为机械族怪兽的同调召唤的素材送去墓地的场合，把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(31480215,0))  --"特殊召唤衍生物"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetCountLimit(1,31480215)
	e3:SetCondition(c31480215.spcon)
	e3:SetTarget(c31480215.sptg)
	e3:SetOperation(c31480215.spop)
	c:RegisterEffect(e3)
	-- 此外，把自己场上1只名字带有「幻兽机」的怪兽解放才能发动。这张卡的等级上升1星。「幻兽机 暴风雪莺」的效果1回合只能发动1次。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(31480215,1))  --"等级上升"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,31480215)
	e4:SetCost(c31480215.lvcost)
	e4:SetOperation(c31480215.lvop)
	c:RegisterEffect(e4)
end
-- 同调素材诱发效果的发动条件：这张卡当前位于墓地、因同调召唤作为素材送墓且所同调召唤的怪兽为机械族
function c31480215.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO
		and e:GetHandler():GetReasonCard():IsRace(RACE_MACHINE)
end
-- 衍生物特召效果的target（必发效果chk==0恒返回true），设置衍生物与特殊召唤的操作信息
function c31480215.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的衍生物生成操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 设置当前连锁的特殊召唤操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 衍生物特召效果的处理函数：先对tp注册本回合不能特殊召唤风属性以外怪兽的自肃，再在有空位且允许特召时生成并特殊召唤1只「幻兽机衍生物」
function c31480215.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个效果适用过的回合，自己不能把风属性以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c31480215.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家tp注册本回合有效的风属性以外特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
	-- 检查自己场上是否还有可用的怪兽区域空位，没有则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 检查玩家tp能否特殊召唤机械族·风属性·3星·攻/守0的「幻兽机衍生物」
	if Duel.IsPlayerCanSpecialSummonMonster(tp,31533705,0x101b,TYPES_TOKEN_MONSTER,0,0,3,RACE_MACHINE,ATTRIBUTE_WIND) then
		-- 创建1只「幻兽机衍生物」卡片对象（卡号31480216）
		local token=Duel.CreateToken(tp,31480216)
		-- 将创建的「幻兽机衍生物」表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 特殊召唤限制的过滤函数：禁止特殊召唤风属性以外的怪兽
function c31480215.splimit(e,c,tp,sumtp,sumpos)
	-- [规范建议 / YGO392] 诊断称GetAttribute()~=ATTRIBUTE_WIND会错判多属性怪兽；但经核查官方FAQ fid=23509及ocgcore/libcard.cpp:1305，包含风属性的多属性怪兽同时视为风属性与风属性以外，此时GetAttribute()~=ATTRIBUTE_WIND与IsNonAttribute(ATTRIBUTE_WIND)（判定attribute & (ATTRIBUTE_ALL & ~ATTRIBUTE_WIND)）对单属性和多属性怪兽返回结果其实一致，真正差异仅在于无属性(0)等边界（~=返回true而IsNonAttribute返回false）。仍推荐改用c:IsNonAttribute(ATTRIBUTE_WIND)以准确表达位掩码语义。
	return c:GetAttribute()~=ATTRIBUTE_WIND
end
-- 等级上升效果的发动cost：检查并解放自己场上这张卡以外的1只「幻兽机」(0x101b)怪兽
function c31480215.lvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在除自身外至少1只可解放的「幻兽机」(0x101b)怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,e:GetHandler(),0x101b) end
	-- 让玩家选择除自身外的1只「幻兽机」怪兽作为解放cost
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,e:GetHandler(),0x101b)
	-- 将选中的怪兽以cost原因解放
	Duel.Release(g,REASON_COST)
end
-- 等级上升效果的处理函数：若这张卡仍在场上且表侧表示并保持联系，则令其等级上升1星
function c31480215.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的等级上升1星。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
