--焔凰神－ネフティス
-- 效果：
-- 包含仪式怪兽的怪兽2只以上
-- ①：这张卡得到作为这张卡的连接素材的仪式怪兽数量的以下效果。
-- ●1只以上：这张卡不会被战斗破坏。
-- ●2只以上：这张卡的攻击力上升1200，不会被效果破坏。
-- ●3只：这张卡的攻击力上升1200，不会成为效果的对象。
-- ②：只要这张卡在额外怪兽区域存在，对方不能选择主要怪兽区域的「奈芙提斯」怪兽作为攻击对象。
function c87054946.initial_effect(c)
	-- 定义连接召唤手续：使用2只以上怪兽（无单卡限制），且素材组合须满足c87054946.lcheck（包含仪式怪兽）
	aux.AddLinkProcedure(c,nil,2,nil,c87054946.lcheck)
	c:EnableReviveLimit()
	-- 对应效果①：这张卡得到作为这张卡的连接素材的仪式怪兽数量的以下效果。●1只以上：这张卡不会被战斗破坏。●2只以上：这张卡的攻击力上升1200，不会被效果破坏。●3只：这张卡的攻击力上升1200，不会成为效果的对象。（按官方补充说明，「得到效果」本身不算作怪兽效果，得到的各●项均为永续效果）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c87054946.regcon)
	e1:SetOperation(c87054946.regop)
	c:RegisterEffect(e1)
	-- 对应效果②：只要这张卡在额外怪兽区域存在，对方不能选择主要怪兽区域的「奈芙提斯」怪兽作为攻击对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(c87054946.atcon)
	e2:SetValue(c87054946.atlimit)
	c:RegisterEffect(e2)
end
-- 连接素材整体检查：素材组g中必须存在至少1只作为连接素材视为仪式怪兽（TYPE_RITUAL）的怪兽
function c87054946.lcheck(g,lc)
	return g:IsExists(Card.IsLinkType,1,nil,TYPE_RITUAL)
end
-- 触发条件检查：确认这张卡是以连接召唤（SUMMON_TYPE_LINK）方式特殊召唤的
function c87054946.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 连接召唤成功时（不入连锁），统计作为连接素材的仪式怪兽数量ct，并按ct>=1、ct>=2、ct==3依次为自身注册对应的永续效果及客户端提示标记
function c87054946.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetMaterial():FilterCount(Card.IsLinkType,nil,TYPE_RITUAL)
	if ct>=1 then
		-- 对应效果①的●1只以上：这张卡不会被战斗破坏。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(87054946,0))  --"1只以上怪兽为素材"
	end
	if ct>=2 then
		-- 对应效果①的●2只以上：这张卡的攻击力上升1200（以带EFFECT_FLAG_SINGLE_RANGE的自身永续效果实现）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetRange(LOCATION_MZONE)
		e2:SetValue(1200)
		-- 设置该永续加攻效果在离场、变里侧等标准事件时重置。注：静态分析报告YGO401在此处属误报——按官方补充说明，●2只以上「攻击力上升1200」是连接素材赋予的永续效果（脚本以EFFECT_FLAG_SINGLE_RANGE+LOCATION_MZONE且不带EFFECT_FLAG_CANNOT_DISABLE实现），并非适用自身的发动效果攻守变更（FAQ 18191）。在ocgcore中，临时无效期间effect::is_available()会使其正常失效、无效结束后恢复适用；若盲目添加+RESET_DISABLE，反而会导致临时无效结束后该永续加攻效果被永久重置删除。
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
		-- 对应效果①的●2只以上：不会被效果破坏。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e3:SetValue(1)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e3)
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(87054946,1))  --"2只以上怪兽为素材"
	end
	if ct==3 then
		-- 对应效果①的●3只：这张卡的攻击力上升1200（以带EFFECT_FLAG_SINGLE_RANGE的自身永续效果实现，可与●2只以上叠加合计上升2400）。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e4:SetCode(EFFECT_UPDATE_ATTACK)
		e4:SetRange(LOCATION_MZONE)
		e4:SetValue(1200)
		-- 设置该永续加攻效果在离场、变里侧等标准事件时重置。注：静态分析报告YGO401在此处属误报——按官方补充说明，●3只「攻击力上升1200」是连接素材赋予的永续效果（脚本以EFFECT_FLAG_SINGLE_RANGE+LOCATION_MZONE且不带EFFECT_FLAG_CANNOT_DISABLE实现），并非适用自身的发动效果攻守变更（FAQ 18191）。在ocgcore中，临时无效期间effect::is_available()会使其正常失效、无效结束后恢复适用；若盲目添加+RESET_DISABLE，反而会导致临时无效结束后该永续加攻效果被永久重置删除。
		e4:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e4)
		-- 对应效果①的●3只：不会成为效果的对象。
		local e5=Effect.CreateEffect(c)
		e5:SetType(EFFECT_TYPE_SINGLE)
		e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e5:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e5:SetRange(LOCATION_MZONE)
		e5:SetValue(1)
		e5:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e5)
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(87054946,2))  --"3只怪兽为素材"
	end
end
-- 永续效果②的适用条件：检查这张卡所在的区域序号是否大于4（即位于额外怪兽区域，序号5或6）
function c87054946.atcon(e)
	return e:GetHandler():GetSequence()>4
end
-- 攻击对象限制过滤：对方不能选择表侧表示、卡名含「奈芙提斯」（0x11f）且序号小于5（即位于主要怪兽区域）的怪兽作为攻击对象
function c87054946.atlimit(e,c)
	return c:IsFaceup() and c:IsSetCard(0x11f) and c:GetSequence()<5
end
