--ヴァイロン・シグマ
-- 效果：
-- 光属性调整＋调整以外的光属性怪兽1只以上
-- 自己场上没有这张卡以外的怪兽存在的场合，这张卡的攻击宣言时才能发动。从自己卡组选择1张装备魔法卡给这张卡装备。
function c48370501.initial_effect(c)
	-- 同调召唤手续：光属性调整＋调整以外的光属性怪兽1只以上。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_LIGHT),aux.NonTuner(Card.IsAttribute,ATTRIBUTE_LIGHT),1)
	c:EnableReviveLimit()
	-- 自己场上没有这张卡以外的怪兽存在的场合，这张卡的攻击宣言时才能发动。从自己卡组选择1张装备魔法卡给这张卡装备。（缺陷：filter 缺少 not c:IsForbidden() 校验，见 id 13）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48370501,0))  --"装备"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c48370501.eqcon)
	e1:SetTarget(c48370501.eqtg)
	e1:SetOperation(c48370501.eqop)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查自己场上怪兽数量是否不超过1只（攻击宣言时自身在场，即没有其他怪兽）。
function c48370501.eqcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查 tp 的怪兽区（LOCATION_MZONE）卡片数量是否小于等于1。
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<=1
end
-- 装备魔法卡过滤函数：筛选装备魔法卡（TYPE_EQUIP）且能以 ec 为正确装备对象的卡片（缺陷：缺少 not c:IsForbidden() 校验，见 id 13）。
function c48370501.filter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- 发动检查函数：确认自己魔法与陷阱区域有空位，且卡组存在可装备给自身的装备魔法卡。
function c48370501.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查 tp 的魔法与陷阱区域（LOCATION_SZONE）可用空格数是否大于0。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查 tp 卡组中是否存在至少1张满足 c48370501.filter 条件的可装备卡片。
		and Duel.IsExistingMatchingCard(c48370501.filter,tp,LOCATION_DECK,0,1,nil,e:GetHandler()) end
end
-- 效果处理函数：确认魔陷区仍有空位且自身仍表侧在场并关联效果后，从卡组选择1张装备魔法卡并装备给自身（缺陷：未过滤被禁止的卡片）。
function c48370501.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时若自己魔陷区已无空位，或自身变为里侧表示/不再与本效果关联，则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 向 tp 发送选择提示信息：“请选择一张装备魔法卡”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(48370501,1))  --"请选择一张装备魔法卡"
	-- 让 tp 从卡组选择1张满足 c48370501.filter 的装备魔法卡（缺陷：缺少 not c:IsForbidden() 过滤）。
	local g=Duel.SelectMatchingCard(tp,c48370501.filter,tp,LOCATION_DECK,0,1,1,nil,c)
	if g:GetCount()>0 then
		-- [真实缺陷 YGO382] 将卡组（场外）选出的装备魔法卡通过 Duel.Equip 置入场上装备给自身，但 c48370501.filter 仅检查了 IsType(TYPE_EQUIP) 和 CheckEquipTarget(ec)，缺少 not c:IsForbidden() 校验。由于 ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，若该装备卡被「禁止令」等效果禁止，脚本会违背 OCG 裁定（fid=14185/14310）仍允许选取并装备。正确做法应在 filter 中补充 and not c:IsForbidden()。
		Duel.Equip(tp,g:GetFirst(),c)
	end
end
