--墓守の長
-- 效果：
-- 这张卡在自己场上只能存在1张。只要这张卡在场上存在，自己的墓地不受「王家长眠之谷」效果的影响。这张卡祭品召唤成功的场合，可以从自己的墓地中特殊召唤1张名称中带有「守墓」的怪兽卡上场。
-- 【静态分析核查：误报/引擎合法惯用法】YGO259 提示脚本未包含「王家长眠之谷」字段代码 0x91，但本卡「自己的墓地不受『王家长眠之谷』效果的影响」是通过 e1 注册专用效果代码 EFFECT_NECRO_VALLEY_IM 实现的，由「王家长眠之谷」及相关墓地封锁判定逻辑直接检测该效果代码，并非通过 0x91 字段代码判断。
function c62473983.initial_effect(c)
	c:SetUniqueOnField(1,0,62473983)
	-- 只要这张卡在场上存在，自己的墓地不受「王家长眠之谷」效果的影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_NECRO_VALLEY_IM)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,0)
	c:RegisterEffect(e1)
	-- 这张卡祭品召唤成功的场合，可以从自己的墓地中特殊召唤1张名称中带有「守墓」的怪兽卡上场。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(c62473983.spcon)
	e2:SetTarget(c62473983.sptg)
	e2:SetOperation(c62473983.spop)
	c:RegisterEffect(e2)
end
-- 定义特殊召唤诱发效果的发动条件函数：检查这张卡是否为上级召唤（祭品召唤）成功。
function c62473983.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 定义过滤函数：判断卡片是否为「守墓」字段（0x2e）且能够通过此效果正常特殊召唤。
function c62473983.filter(c,e,tp)
	return c:IsSetCard(0x2e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义 target 函数：检查自己主要怪兽区是否有空位，且自己墓地是否存在可成为对象并特殊召唤的「守墓」怪兽。
function c62473983.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c62473983.filter(chkc,e,tp) end
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己墓地中至少有1只可成为对象且能特殊召唤的「守墓」怪兽。
		and Duel.IsExistingTarget(c62473983.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家发送提示消息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足过滤条件的「守墓」怪兽作为当前效果的对象。
	local g=Duel.SelectTarget(tp,c62473983.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：声明将把选为对象的1只怪兽特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义 operation 函数：取得对象卡，若仍与本效果有联系则将其表侧表示特殊召唤到自己场上。
function c62473983.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 取得当前连锁中指定的对象卡 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡 tc 表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
