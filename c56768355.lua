--ヴァイロン・アルファ
-- 效果：
-- 名字带有「大日」的调整＋调整以外的怪兽1只以上
-- 这张卡同调召唤成功时，可以选择自己墓地存在的1张装备魔法卡给这张卡装备。有装备卡装备的这张卡不会被装备卡以外的魔法·陷阱卡的效果破坏。
function c56768355.initial_effect(c)
	-- 名字带有「大日」的调整＋调整以外的怪兽1只以上（注册同调召唤手续，0x30 为「大日」字段）
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x30),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这张卡同调召唤成功时，可以选择自己墓地存在的1张装备魔法卡给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(56768355,0))  --"装备"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c56768355.eqcon)
	e1:SetTarget(c56768355.eqtg)
	e1:SetOperation(c56768355.eqop)
	c:RegisterEffect(e1)
	-- 有装备卡装备的这张卡不会被装备卡以外的魔法·陷阱卡的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetCondition(c56768355.indcon)
	e2:SetValue(c56768355.indval)
	c:RegisterEffect(e2)
end
-- ①效果的 condition 条件函数：检查这张卡是否是通过同调召唤方式特殊召唤的
function c56768355.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 过滤函数：检查墓地的卡 c 是否为装备魔法卡且满足装备对象为 ec 的装备条件
function c56768355.filter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- ①效果的 target 函数：检查自己魔法与陷阱区域有空位且自己墓地有可装备给这张卡的装备魔法卡，并取其中1张为对象
function c56768355.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c56768355.filter(chkc,e:GetHandler()) end
	-- 发动可行性检测：检查自己魔法与陷阱区域是否还有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 继续检测自己墓地是否存在至少1张满足 filter 条件（可装备给这张卡的装备魔法卡）的对象
		and Duel.IsExistingTarget(c56768355.filter,tp,LOCATION_GRAVE,0,1,nil,e:GetHandler()) end
	-- 向己方玩家发送选择提示信息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方玩家从自己墓地选择1张满足条件的装备魔法卡作为当前连锁对象
	local g=Duel.SelectTarget(tp,c56768355.filter,tp,LOCATION_GRAVE,0,1,1,nil,e:GetHandler())
	-- 登记本次连锁涉及离开墓地(CATEGORY_LEAVE_GRAVE)的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ①效果的 operation 处理函数：若对象卡仍与效果保持联系，则将其作为装备卡装备给这张卡
function c56768355.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的墓地装备魔法卡对象 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡 tc 作为己方装备卡装备给这张卡 c。（脚本缺陷/YGO382：filter 与 eqop 均缺少 not c:IsForbidden() 校验。经查 ocgcore operations.cpp field::equip 与 libcard.cpp CheckEquipTarget 均不检查 STATUS_FORBIDDEN，若墓地该装备魔法卡正受「禁止令」影响，脚本仍会违规将其置入魔陷区装备，违背禁止令裁定 fid=14185/14310）
		Duel.Equip(tp,tc,c)
	end
end
-- ②效果的 condition 条件函数：检查这张卡当前装备着的卡片数量是否大于 0
function c56768355.indcon(e)
	return e:GetHandler():GetEquipCount()>0
end
-- ②效果的 value 函数：判断破坏来源效果 re 的发动类型是否为魔法或陷阱卡，且不包含装备卡类型（即装备卡以外的魔法·陷阱卡）
function c56768355.indval(e,re)
	if not re then return false end
	local ty=re:GetActiveType()
	return bit.band(ty,TYPE_SPELL+TYPE_TRAP)~=0 and bit.band(ty,TYPE_EQUIP)==0
end
